
import 'package:taqueria_vargas/features/auth/domain/entities/user_entity.dart';

class AuthUserEntity {

    final UserEntity user;
    final String? accessToken;
    final String? refreshToken;

    AuthUserEntity({
        required this.user,
        this.accessToken,
        this.refreshToken,
    });

}
