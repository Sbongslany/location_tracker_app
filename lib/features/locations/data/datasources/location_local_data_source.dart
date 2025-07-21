import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/errors/failures.dart';
import '../models/location_model.dart';

abstract class LocationLocalDataSource {
  Future<void> cacheLocation(LocationModel location);
  Future<List<LocationModel>> getCachedLocations();
}

class LocationLocalDataSourceImpl implements LocationLocalDataSource {
  final SharedPreferences sharedPreferences;
  static const String locationCacheKey = 'cached_locations';

  LocationLocalDataSourceImpl({required this.sharedPreferences});

  @override
  Future<void> cacheLocation(LocationModel location) async {
    try {
      final cached = sharedPreferences.getStringList(locationCacheKey) ?? [];
      cached.add(jsonEncode(location.toJson()));
      await sharedPreferences.setStringList(locationCacheKey, cached);
    } catch (e) {
      throw CacheFailure('Failed to cache location');
    }
  }

  @override
  Future<List<LocationModel>> getCachedLocations() async {
    try {
      final cached = sharedPreferences.getStringList(locationCacheKey) ?? [];
      return cached
          .map((json) => LocationModel.fromJson(jsonDecode(json)))
          .toList();
    } catch (e) {
      throw CacheFailure('Failed to retrieve cached locations');
    }
  }
}