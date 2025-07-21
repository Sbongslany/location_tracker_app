
import 'package:get_it/get_it.dart';
import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:injectable/injectable.dart';
import '../core/network/dio_client.dart';
import '../features/auth/data/datasources/auth_remote_data_source.dart';
import '../features/auth/data/repositories/auth_repository_impl.dart';
import '../features/auth/domain/repositories/auth_repository.dart';
import '../features/auth/domain/usecases/login_usecase.dart';
import '../features/auth/domain/usecases/logout_usecase.dart';
import '../features/auth/domain/usecases/register_usecase.dart';
import '../features/auth/presentation/bloc/auth_bloc.dart';
import '../features/locations/data/datasources/location_local_data_source.dart';
import '../features/locations/data/datasources/location_remote_data_source.dart';
import '../features/locations/data/repositories/location_repository_impl.dart';
import '../features/locations/domain/repositories/location_repository.dart';
import '../features/locations/domain/usecases/get_location_history.dart';
import '../features/locations/domain/usecases/send_location_update.dart';
import '../features/locations/domain/usecases/start_location_tracking.dart';
import '../features/locations/presentation/bloc/location_bloc.dart';

final getIt = GetIt.instance;

Future<void> configureDependencies() async {
  // External
  final sharedPreferences = await SharedPreferences.getInstance();
  getIt.registerSingleton<SharedPreferences>(sharedPreferences);

  final dio = Dio();
  getIt.registerSingleton<Dio>(dio);

  getIt.registerSingleton<DioClient>(
    DioClient(dio: dio, sharedPreferences: sharedPreferences),
  );

  // Auth Data sources
  getIt.registerSingleton<AuthRemoteDataSource>(
    AuthRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  // Auth Repositories
  getIt.registerSingleton<AuthRepository>(
    AuthRepositoryImpl(
      remoteDataSource: getIt<AuthRemoteDataSource>(),
      sharedPreferences: sharedPreferences,
    ),
  );

  // Auth Use cases
  getIt.registerSingleton<LoginUseCase>(
    LoginUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerSingleton<RegisterUseCase>(
    RegisterUseCase(repository: getIt<AuthRepository>()),
  );

  getIt.registerSingleton<LogoutUseCase>(
    LogoutUseCase(repository: getIt<AuthRepository>()),
  );

  // Auth Bloc
  getIt.registerFactory<AuthBloc>(
        () => AuthBloc(
      loginUseCase: getIt<LoginUseCase>(),
      registerUseCase: getIt<RegisterUseCase>(),
      logoutUseCase: getIt<LogoutUseCase>(),
    ),
  );

  // Location Data sources
  getIt.registerSingleton<LocationRemoteDataSource>(
    LocationRemoteDataSourceImpl(dio: getIt<DioClient>().dio),
  );

  getIt.registerSingleton<LocationLocalDataSource>(
    LocationLocalDataSourceImpl(sharedPreferences: sharedPreferences),
  );

  // Location Repositories
  getIt.registerSingleton<LocationRepository>(
    LocationRepositoryImpl(
      remoteDataSource: getIt<LocationRemoteDataSource>(),
      localDataSource: getIt<LocationLocalDataSource>(),
    ),
  );

  // Location Use cases
  getIt.registerSingleton<SendLocationUpdate>(
    SendLocationUpdate(repository: getIt<LocationRepository>()),
  );

  getIt.registerSingleton<GetLocationHistory>(
    GetLocationHistory(repository: getIt<LocationRepository>()),
  );

  getIt.registerSingleton<StartLocationTracking>(
    StartLocationTracking(),
  );

  // Location Bloc
  getIt.registerFactory<LocationBloc>(
        () => LocationBloc(
      sendLocationUpdate: getIt<SendLocationUpdate>(),
      getLocationHistory: getIt<GetLocationHistory>(),
      startLocationTracking: getIt<StartLocationTracking>(),
    ),
  );
}