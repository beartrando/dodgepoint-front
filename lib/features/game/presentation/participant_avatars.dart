import 'package:front/domain/profile/value_objects/profile_avatar.dart';

/// Аватарки участников арены по profileId. Заполняется экраном игры по мере
/// загрузки профилей; рендер берёт отсюда то, что уже известно.
class ParticipantAvatars {
  final Map<String, ProfileAvatar> _avatars = {};
  final Set<String> _requested = {};

  ProfileAvatar? of(String profileId) => _avatars[profileId];

  void set(String profileId, ProfileAvatar avatar) => _avatars[profileId] = avatar;

  /// Отмечает профиль как запрошенный; false — если он уже был запрошен.
  bool markRequested(String profileId) => _requested.add(profileId);
}
