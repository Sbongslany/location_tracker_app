import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../data/models/auth_model.dart';
import '../repositories/auth_repository.dart';


class RegisterUseCase {
  final AuthRepository repository;

  RegisterUseCase({required this.repository});

  Future<Either<Failure, RegisterResponse>> call(AuthModel authModel) async {
    return await repository.register(authModel);
  }
}