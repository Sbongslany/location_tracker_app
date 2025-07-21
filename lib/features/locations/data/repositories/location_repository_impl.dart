import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../domain/entities/location_entity.dart';
import '../../domain/repositories/location_repository.dart';
import '../datasources/location_local_data_source.dart';
import '../datasources/location_remote_data_source.dart';
import '../models/location_model.dart';

class LocationRepositoryImpl implements LocationRepository {
  final LocationRemoteDataSource remoteDataSource;
  final LocationLocalDataSource localDataSource;

  LocationRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<Either<Failure, void>> sendLocation(LocationEntity location) async {
    try {
      final locationModel = LocationModel(
        userId: location.userId,
        latitude: location.latitude,
        longitude: location.longitude,
        timestamp: location.timestamp,
      );
      await remoteDataSource.sendLocation(locationModel);
      await localDataSource.cacheLocation(locationModel);
      return right(null);
    } on Failure catch (failure) {
      return left(failure);
    }
  }

  @override
  Future<Either<Failure, List<LocationEntity>>> getLocationHistory() async {
    try {
      final locations = await remoteDataSource.getLocationHistory();
      return right(locations);
    } on Failure catch (failure) {
      return left(failure);
    }
  }
}