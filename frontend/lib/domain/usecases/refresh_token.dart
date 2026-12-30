import '../repositories/i_auth_repository.dart';

class RefreshToken {
  const RefreshToken(this._repository);
  final IAuthRepository _repository;

  Future<AuthResult> call() => _repository.refreshToken();
}
