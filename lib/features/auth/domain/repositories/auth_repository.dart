
import 'package:fpdart/fpdart.dart';

import '../../../../core/errors/failures.dart';
import '../../data/models/auth_model.dart';


abstract class AuthRepository {
  Future<Either<Failure, LoginResponse>> login(AuthModel authModel);
  Future<Either<Failure, RegisterResponse>> register(AuthModel authModel);
  Future<Either<Failure, void>> logout();
}