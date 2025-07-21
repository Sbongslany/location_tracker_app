
import 'package:geolocator/geolocator.dart';

class AppConstants {
  static const String baseUrl = 'http://192.168.0.161:8000'; // Replace with your IP please
  static const String loginEndpoint = '/auth/login';
  static const String registerEndpoint = '/auth/register';
  static const String locationEndpoint = '/location';
  static const String locationsEndpoint = '/locations';
  static const String websocketEndpoint = 'ws://192.168.0.161:8000/ws'; // Replace with your IP please
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';

  // Animation durations
  static const Duration animationDuration = Duration(milliseconds: 300);
  static const Duration splashDuration = Duration(seconds: 2);

  // Location settings
  static const Duration locationTimeout = Duration(seconds: 10);
  static const LocationAccuracy locationAccuracy = LocationAccuracy.high;
  static const Duration locationUpdateInterval = Duration(seconds: 30);
}