import '../repositories/i_auth_repository.dart';

class Login {
  const Login(this._repository);
  final IAuthRepository _repository;

  Future<AuthResult> call(String email, String password) =>
      _repository.login(email, password);
}
