import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/location_entity.dart';
import '../repositories/location_repository.dart';

class GetLocationHistory {
  final LocationRepository repository;

  GetLocationHistory({required this.repository});

  Future<Either<Failure, List<LocationEntity>>> call() async {
    return await repository.getLocationHistory();
  }
}