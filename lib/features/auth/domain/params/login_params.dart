import 'package:meta/meta.dart';

@immutable
class LoginParams {
  final String identifier;
  final String password;

  const LoginParams({
    required this.identifier,
    required this.password,
  });

  Map<String, dynamic> toJson() {
    return {
      'identifier': identifier,
      'password': password,
    };
  }
}
