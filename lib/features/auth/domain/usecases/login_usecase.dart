import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../data/models/auth_model.dart';
import '../repositories/auth_repository.dart';


class LoginUseCase {
  final AuthRepository repository;

  LoginUseCase({required this.repository});

  Future<Either<Failure, LoginResponse>> call(AuthModel authModel) async {
    return await repository.login(authModel);
  }
}