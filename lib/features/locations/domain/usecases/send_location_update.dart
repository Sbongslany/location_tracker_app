import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../entities/location_entity.dart';
import '../repositories/location_repository.dart';

class SendLocationUpdate {
  final LocationRepository repository;

  SendLocationUpdate({required this.repository});

  Future<Either<Failure, void>> call(LocationEntity location) async {
    return await repository.sendLocation(location);
  }
}