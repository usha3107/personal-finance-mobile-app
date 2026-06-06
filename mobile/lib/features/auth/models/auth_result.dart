import 'user_model.dart';

sealed class AuthResult {
  const AuthResult();
}

class AuthSuccess extends AuthResult {
  final UserModel user;
  final String accessToken;
  final String refreshToken;

  const AuthSuccess({
    required this.user,
    required this.accessToken,
    required this.refreshToken,
  });
}

class AuthFailure extends AuthResult {
  final String message;

  const AuthFailure({required this.message});
}
