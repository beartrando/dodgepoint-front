/// All gameplay tuning in one place. Distances are world units, times seconds,
/// speeds world units per second.
class GameConfig {
  // World
  final double arenaSize;

  /// How many world units fit into the shorter side of the screen.
  final double visibleWorldSize;

  // Player
  final double playerRadius;
  final double playerSpeed;
  final int startLives;
  final int livesPerLevel;
  final double invulnerabilityDuration;

  // Player shooting
  final double autoFireInterval;
  final double fireButtonCooldown;
  final double playerProjectileSpeed;
  final double playerProjectileLifetime;

  /// Lateral shift of the aim point at full deflection of the aim slider.
  final double aimMaxOffset;

  // Enemies
  final double enemyRadius;
  final double enemySpeed;
  final double enemyTurnIntervalMin;
  final double enemyTurnIntervalMax;
  final double enemyFireIntervalMin;
  final double enemyFireIntervalMax;

  /// Enemies only shoot when the player is within this distance.
  final double enemyFireRange;

  /// Maximum aim error of enemy shots, radians (either side).
  final double enemyAimSpread;
  final double enemyProjectileSpeed;
  final double enemyProjectileLifetime;
  final double enemyMinSpawnDistance;

  // Projectiles
  final double projectileRadius;

  // Pickups
  final double pickupRadius;
  final double pickupMinSpawnDistance;

  const GameConfig({
    this.arenaSize = 2000,
    this.visibleWorldSize = 800,
    this.playerRadius = 18,
    this.playerSpeed = 260,
    this.startLives = 5,
    this.livesPerLevel = 1,
    this.invulnerabilityDuration = 1.0,
    this.autoFireInterval = 0.6,
    this.fireButtonCooldown = 0.2,
    this.playerProjectileSpeed = 620,
    this.playerProjectileLifetime = 2.5,
    this.aimMaxOffset = 160,
    this.enemyRadius = 18,
    this.enemySpeed = 110,
    this.enemyTurnIntervalMin = 1,
    this.enemyTurnIntervalMax = 3,
    this.enemyFireIntervalMin = 2,
    this.enemyFireIntervalMax = 3,
    this.enemyFireRange = 650,
    this.enemyAimSpread = 0.15,
    this.enemyProjectileSpeed = 280,
    this.enemyProjectileLifetime = 3,
    this.enemyMinSpawnDistance = 400,
    this.projectileRadius = 5,
    this.pickupRadius = 14,
    this.pickupMinSpawnDistance = 250,
  });
}
