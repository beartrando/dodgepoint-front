import 'package:front/domain/profile/entities/profile.dart';
import 'package:front/domain/profile/value_objects/profile_id.dart';
import 'package:front/domain/profile/value_objects/profile_nickname.dart';
import 'package:front/infrastructure/http/clients/authorized_http_client.dart';
import 'package:front/infrastructure/proto/converters/profile/profile_response_converter.dart';
import 'package:front/infrastructure/proto/converters/user/user_response_converter.dart';

class ProfileClient {
  final AuthorizedHttpClient authorizedHttpClient;

  ProfileClient(this.authorizedHttpClient);

  Future<Profile> getMe() async {
    final response = await authorizedHttpClient.get('/profile/getMe');

    return ProfileResponseConverter.fromString(response.body);
  }

  Future<Profile> getProfile(ProfileId profileId) async {
    final response = await authorizedHttpClient.get(
      '/profile/get',
      query: {'profileId': profileId.value},
    );

    return ProfileResponseConverter.fromString(response.body);
  }

  /// [avatar] — `""`, `preset:<n>`, текущий `gravatar:<hash>` или
  /// [ProfileAvatar.gravatarRequest] вместе с [email].
  Future<Profile> update({
    required ProfileNickname nickname,
    required String avatar,
    String? email,
  }) async {
    final response = await authorizedHttpClient.post(
      '/profile/update',
      body: {
        'nickname': nickname.value,
        'avatar': avatar,
        'email': ?email,
      },
    );

    return ProfileResponseConverter.fromString(response.body);
  }

  /// Email текущего пользователя из auth (пустая строка, если не задан).
  Future<String> getMyEmail() async {
    final response = await authorizedHttpClient.get('/auth/getMe');

    return UserResponseConverter.fromString(response.body).email;
  }
}
