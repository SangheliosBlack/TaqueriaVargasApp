import 'user_dto.dart';

class UserLoginResponseDTO {
  final UserDTO user;
  final String? accessToken;
  final String? refreshToken;

  UserLoginResponseDTO({
    required this.user,
    this.accessToken,
    this.refreshToken,
  });

  factory UserLoginResponseDTO.fromJson(Map<String, dynamic> map) {
    final userData = map['user'] is Map<String, dynamic>
        ? map['user'] as Map<String, dynamic>
        : map;

    return UserLoginResponseDTO(
      user: UserDTO.fromJson(userData),
      accessToken: map['accessToken']?.toString(),
      refreshToken: map['refreshToken']?.toString(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'user': user.toMap(),
      'accessToken': accessToken,
      'refreshToken': refreshToken,
    };
  }
}
