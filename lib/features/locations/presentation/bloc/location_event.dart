import '../../domain/entities/location_entity.dart';

abstract class LocationEvent {}

class StartTrackingEvent extends LocationEvent {}

class SendLocationEvent extends LocationEvent {
  final LocationEntity location;

  SendLocationEvent(this.location);
}

class FetchLocationHistoryEvent extends LocationEvent {}