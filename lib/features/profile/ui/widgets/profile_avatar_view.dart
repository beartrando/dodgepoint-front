import 'package:flutter/material.dart';
import 'package:front/domain/profile/value_objects/profile_avatar.dart';

/// Предустановленные аватарки: Material-иконка на цветном круге.
class AvatarPreset {
  final IconData icon;
  final Color color;

  const AvatarPreset(this.icon, this.color);

  /// Индексы 1..[ProfileAvatar.presetCount].
  static const Map<int, AvatarPreset> all = {
    1: AvatarPreset(Icons.pets, Colors.orange),
    2: AvatarPreset(Icons.rocket_launch, Colors.indigo),
    3: AvatarPreset(Icons.local_florist, Colors.green),
    4: AvatarPreset(Icons.bolt, Colors.purple),
  };
}

/// Круглая аватарка профиля. Если аватарки нет — показывает [fallback]
/// (по умолчанию — серый круг с иконкой человека).
class ProfileAvatarView extends StatelessWidget {
  final ProfileAvatar avatar;
  final double size;
  final Widget? fallback;

  const ProfileAvatarView({
    required this.avatar,
    this.size = 40,
    this.fallback,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final presetIndex = avatar.presetIndex;
    final preset = presetIndex == null ? null : AvatarPreset.all[presetIndex];

    if (preset != null) {
      return _circle(
        color: preset.color,
        child: Icon(preset.icon, size: size * 0.6, color: Colors.white),
      );
    }

    final gravatarUrl = avatar.gravatarUrl(size: (size * 2).round());

    if (gravatarUrl != null) {
      return ClipOval(
        child: Image.network(
          gravatarUrl,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _default(),
        ),
      );
    }

    return fallback ?? _default();
  }

  Widget _default() {
    return _circle(
      color: Colors.grey.shade700,
      child: Icon(Icons.person, size: size * 0.6, color: Colors.white),
    );
  }

  Widget _circle({required Color color, required Widget child}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: child,
    );
  }
}
