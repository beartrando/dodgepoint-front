import 'package:front/domain/profile/entities/profile.dart';
import 'package:front/domain/profile/value_objects/profile_id.dart';
import 'package:front/domain/profile/value_objects/profile_nickname.dart';
import 'package:front/features/profile/infrastructure/api/profile_client.dart';

class ProfileRepository {
  final ProfileClient _client;

  ProfileRepository(this._client);

  Future<Profile> getMe() async {
    return await _client.getMe();
  }

  Future<Profile> get(ProfileId id) async {
    return await _client.getProfile(id);
  }

  Future<Profile> update({
    required ProfileNickname nickname,
    required String avatar,
    String? email,
  }) async {
    return await _client.update(
      nickname: nickname,
      avatar: avatar,
      email: email,
    );
  }

  Future<String> getMyEmail() async {
    return await _client.getMyEmail();
  }
}
