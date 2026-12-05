import 'dart:convert';

import 'package:front/contracts/proto/auth.pb.dart' as auth_proto;

class UserResponseConverter {
  static auth_proto.UserObject fromString(String? userResponse) {
    if (userResponse == null || userResponse.isEmpty) {
      throw Exception('Empty user response');
    }

    final response = auth_proto.UserResponse()
      ..mergeFromProto3Json(jsonDecode(userResponse), ignoreUnknownFields: true);

    if (response.hasUser()) {
      return response.user;
    }

    if (response.hasError()) {
      throw response.error;
    }

    throw Exception('Empty user response');
  }
}
