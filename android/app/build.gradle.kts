import java.util.Properties
import java.io.FileInputStream
import java.util.Base64

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")

if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

// Игра сборки (TASK-60): --dart-define=GAME=spinswordarena собирает Spin Sword Arena —
// свой package id, название и иконки (оверлей brand/spinswordarena/android/res). Flutter
// передаёт dart-define в Gradle свойством dart-defines: base64 через запятую.
val dartDefines: Map<String, String> = (project.findProperty("dart-defines") as String?)
    ?.split(",")
    ?.mapNotNull {
        val pair = String(Base64.getDecoder().decode(it)).split("=", limit = 2)
        if (pair.size == 2) pair[0] to pair[1] else null
    }
    ?.toMap()
    ?: emptyMap()
// Shadow Commandos Zone (TASK-262) — так же, GAME=shadowcommandoszone.
val brand = dartDefines["GAME"]?.takeIf { it in listOf("spinswordarena", "shadowcommandoszone") }

android {
    namespace = "org.beartrando.dodgepoint"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        applicationId = "org.beartrando.${brand ?: "dodgepoint"}"
        manifestPlaceholders["appLabel"] = when (brand) {
            "spinswordarena" -> "Spin Sword Arena"
            "shadowcommandoszone" -> "Shadow Commandos Zone"
            else -> "Dodgepoint"
        }

        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        create("release") {
            keyAlias = keystoreProperties.getProperty("keyAlias")
            keyPassword = keystoreProperties.getProperty("keyPassword")
            storePassword = keystoreProperties.getProperty("storePassword")
            storeFile = file(keystoreProperties.getProperty("storeFile"))
        }
    }

    // Ресурсы build type перекрывают main без конфликта дубликатов.
    if (brand != null) {
        listOf("debug", "profile", "release").forEach { sourceSets.maybeCreate(it).res.srcDir("../../brand/$brand/android/res") }
    }

    buildTypes {
        // Замеры (TASK-242): ставится рядом с игрой из магазина, а не вместо неё.
        getByName("profile") {
            applicationIdSuffix = ".profile"
        }
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")

            // optional but recommended for Play Store
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

// KGP 2.4: kotlinOptions внутри android {} удалён (deprecated → error), цель — JVM 17
kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}
