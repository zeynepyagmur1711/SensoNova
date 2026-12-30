import '../repositories/i_auth_repository.dart';

class Logout {
  const Logout(this._repository);
  final IAuthRepository _repository;

  Future<void> call() => _repository.logout();
}
