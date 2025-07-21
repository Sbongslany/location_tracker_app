class LocationEntity {
  final int userId;
  final double latitude;
  final double longitude;
  final String timestamp;

  const LocationEntity({
    required this.userId,
    required this.latitude,
    required this.longitude,
    required this.timestamp,
  });
}