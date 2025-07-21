
import 'package:dio/dio.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../models/location_model.dart';

abstract class LocationRemoteDataSource {
  Future<void> sendLocation(LocationModel location);
  Future<List<LocationModel>> getLocationHistory();
}

class LocationRemoteDataSourceImpl implements LocationRemoteDataSource {
  final Dio dio;

  LocationRemoteDataSourceImpl({required this.dio});

  @override
  Future<void> sendLocation(LocationModel location) async {
    try {
      final response = await dio.post(
        AppConstants.locationEndpoint,
        data: location.toJson(),
      );
      if (response.statusCode != 201) {
        throw ServerFailure('Failed to send location: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['detail'] ?? 'Failed to send location');
    }
  }

  @override
  Future<List<LocationModel>> getLocationHistory() async {
    try {
      final response = await dio.get(AppConstants.locationsEndpoint);
      if (response.statusCode == 200) {
        return (response.data as List<dynamic>)
            .map((json) => LocationModel.fromJson(json))
            .toList();
      } else {
        throw ServerFailure('Failed to fetch location history: ${response.statusMessage}');
      }
    } on DioException catch (e) {
      throw ServerFailure(e.response?.data['detail'] ?? 'Failed to fetch location history');
    }
  }
}