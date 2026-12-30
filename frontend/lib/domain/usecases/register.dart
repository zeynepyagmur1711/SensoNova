import '../entities/user_role.dart';
import '../repositories/i_auth_repository.dart';

class Register {
  const Register(this._repository);
  final IAuthRepository _repository;

  Future<AuthResult> call(String email, String password, UserRole role) =>
      _repository.register(email, password, role);
}
