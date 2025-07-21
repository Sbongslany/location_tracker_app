import '../../domain/entities/location_entity.dart';

abstract class LocationState {}

class LocationInitial extends LocationState {}

class LocationLoading extends LocationState {}

class LocationTrackingStarted extends LocationState {}

class LocationUpdated extends LocationState {
  final LocationEntity location;

  LocationUpdated(this.location);
}

class LocationHistoryLoaded extends LocationState {
  final List<LocationEntity> locations;

  LocationHistoryLoaded(this.locations);
}

class LocationError extends LocationState {
  final String message;

  LocationError(this.message);
}