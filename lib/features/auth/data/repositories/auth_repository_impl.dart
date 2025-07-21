
import 'package:fpdart/fpdart.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jwt_decode/jwt_decode.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';
import '../models/auth_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SharedPreferences sharedPreferences;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.sharedPreferences,
  });

  @override
  Future<Either<Failure, LoginResponse>> login(AuthModel authModel) async {
    try {
      final response = await remoteDataSource.login(authModel);
      final token = response.accessToken;
      final payload = Jwt.parseJwt(token);
      final userId = payload['user_id'].toString();
      final userEmail = payload['sub'].toString();
      await sharedPreferences.setString(AppConstants.tokenKey, token);
      await sharedPreferences.setString('user_id', userId);
      print('Stored Token: $token, User ID: $userId, Email: $userEmail');
      return right(response.copyWith(userId: userId, email: userEmail));
    } on Failure catch (failure) {
      return left(failure);
    }
  }

  @override
  Future<Either<Failure, RegisterResponse>> register(AuthModel authModel) async {
    try {
      final response = await remoteDataSource.register(authModel);
      return right(response);
    } on Failure catch (failure) {
      return left(failure);
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await sharedPreferences.remove(AppConstants.tokenKey);
      await sharedPreferences.remove('user_id');
      return right(null);
    } catch (e) {
      return left(const CacheFailure('Failed to logout'));
    }
  }
}