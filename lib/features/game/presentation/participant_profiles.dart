import 'package:front/domain/profile/value_objects/profile_avatar.dart';

/// Ник и аватарка участников арены по profileId (DODGEPOINT-20). Заполняется
/// экраном игры по мере загрузки профилей; рендер берёт отсюда то, что уже
/// известно. Пока профиль не загружен — кружок без аватарки и без подписи.
class ParticipantProfiles {
  final Map<String, ProfileAvatar> _avatars = {};
  final Map<String, String> _nicknames = {};
  final Set<String> _requested = {};

  ProfileAvatar? avatarOf(String profileId) => _avatars[profileId];

  String? nicknameOf(String profileId) => _nicknames[profileId];

  void set(String profileId, {required ProfileAvatar avatar, required String nickname}) {
    _avatars[profileId] = avatar;
    _nicknames[profileId] = nickname;
  }

  /// Отмечает профиль как запрошенный; false — если он уже был запрошен.
  bool markRequested(String profileId) => _requested.add(profileId);
}
