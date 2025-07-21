
import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../models/auth_model.dart';

abstract class AuthRemoteDataSource {
  Future<LoginResponse> login(AuthModel authModel);
  Future<RegisterResponse> register(AuthModel authModel);
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final Dio dio;

  AuthRemoteDataSourceImpl({required this.dio});

  @override
  Future<LoginResponse> login(AuthModel authModel) async {
    try {
      final response = await dio.post(
        '${AppConstants.baseUrl}${AppConstants.loginEndpoint}',
        data: authModel.toJson(),
      );
      return LoginResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['detail'] ?? 'Login failed');
    }
  }

  @override
  Future<RegisterResponse> register(AuthModel authModel) async {
    try {
      final response = await dio.post(
        '${AppConstants.baseUrl}${AppConstants.registerEndpoint}',
        data: authModel.toJson(),
      );
      return RegisterResponse.fromJson(response.data);
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['detail'] ?? 'Registration failed');
    }
  }
}