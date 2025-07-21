import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/usecases/get_location_history.dart';
import '../../domain/usecases/send_location_update.dart';
import '../../domain/usecases/start_location_tracking.dart';
import 'location_event.dart';
import 'location_state.dart';

class LocationBloc extends Bloc<LocationEvent, LocationState> {
  final SendLocationUpdate sendLocationUpdate;
  final GetLocationHistory getLocationHistory;
  final StartLocationTracking startLocationTracking;

  LocationBloc({
    required this.sendLocationUpdate,
    required this.getLocationHistory,
    required this.startLocationTracking,
  }) : super(LocationInitial()) {
    on<StartTrackingEvent>(_onStartTracking);
    on<SendLocationEvent>(_onSendLocation);
    on<FetchLocationHistoryEvent>(_onFetchLocationHistory);
  }

  Future<void> _onStartTracking(
      StartTrackingEvent event,
      Emitter<LocationState> emit,
      ) async {
    emit(LocationLoading());
    final result = await startLocationTracking();
    result.fold(
          (failure) => emit(LocationError(failure.message)),
          (_) => emit(LocationTrackingStarted()),
    );
  }

  Future<void> _onSendLocation(
      SendLocationEvent event,
      Emitter<LocationState> emit,
      ) async {
    emit(LocationLoading());
    final result = await sendLocationUpdate(event.location);
    result.fold(
          (failure) => emit(LocationError(failure.message)),
          (_) => emit(LocationUpdated(event.location)),
    );
  }

  Future<void> _onFetchLocationHistory(
      FetchLocationHistoryEvent event,
      Emitter<LocationState> emit,
      ) async {
    emit(LocationLoading());
    final result = await getLocationHistory();
    result.fold(
          (failure) => emit(LocationError(failure.message)),
          (locations) => emit(LocationHistoryLoaded(locations)),
    );
  }
}