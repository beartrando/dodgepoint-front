import 'package:front/domain/profile/value_objects/profile_avatar.dart';

/// Ник и аватарка участников арены по profileId (DODGEPOINT-20). Заполняется
/// экраном игры по мере загрузки профилей; рендер берёт отсюда то, что уже
/// известно. Пока профиль не загружен — кружок без аватарки и без подписи.
class ParticipantProfiles {
  /// Через сколько после неудачной загрузки профиль можно запросить снова.
  static const Duration retryAfter = Duration(seconds: 5);

  final DateTime Function() _now;

  ParticipantProfiles({DateTime Function()? now}) : _now = now ?? DateTime.now;

  final Map<String, ProfileAvatar> _avatars = {};
  final Map<String, String> _nicknames = {};
  final Set<String> _requested = {};
  final Map<String, DateTime> _failedAt = {};

  ProfileAvatar? avatarOf(String profileId) => _avatars[profileId];

  String? nicknameOf(String profileId) => _nicknames[profileId];

  void set(String profileId, {required ProfileAvatar avatar, required String nickname}) {
    _avatars[profileId] = avatar;
    _nicknames[profileId] = nickname;
    _failedAt.remove(profileId);
  }

  /// Отмечает профиль как запрошенный; false — если он уже запрошен (или
  /// загружен). После неудачи ([markFailed]) — снова true, но не раньше
  /// чем через [retryAfter].
  bool markRequested(String profileId) {
    final failedAt = _failedAt[profileId];
    if (failedAt != null) {
      if (_now().difference(failedAt) < retryAfter) return false;
      _failedAt.remove(profileId);
      return true;
    }
    return _requested.add(profileId);
  }

  /// Загрузка профиля не удалась: через [retryAfter] его можно запросить снова.
  void markFailed(String profileId) {
    if (_nicknames.containsKey(profileId)) return;
    _failedAt[profileId] = _now();
  }
}
