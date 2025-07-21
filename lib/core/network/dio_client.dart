
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class DioClient {
  final Dio dio;

  DioClient({
    required this.dio,
    required SharedPreferences sharedPreferences,
  }) {
    dio.options
      ..baseUrl = AppConstants.baseUrl
      ..connectTimeout = const Duration(seconds: 30)
      ..receiveTimeout = const Duration(seconds: 30)
      ..followRedirects = false // Disable for strict handling
      ..validateStatus = (status) => status != null && status >= 200 && status < 300;

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = sharedPreferences.getString(AppConstants.tokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          print('Request: ${options.method} ${options.uri}');
          print('Headers: ${options.headers}');
          print('Data: ${options.data}');
          return handler.next(options);
        },
        onResponse: (response, handler) {
          print('Response: ${response.statusCode} ${response.data}');
          return handler.next(response);
        },
        onError: (DioException e, handler) {
          print('DioError: ${e.message}, Status: ${e.response?.statusCode}, Response: ${e.response?.data}');
          return handler.next(e);
        },
      ),
    );
  }
}