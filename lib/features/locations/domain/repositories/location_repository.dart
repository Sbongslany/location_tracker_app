import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/location_entity.dart';

abstract class LocationRepository {
  Future<Either<Failure, void>> sendLocation(LocationEntity location);
  Future<Either<Failure, List<LocationEntity>>> getLocationHistory();
}