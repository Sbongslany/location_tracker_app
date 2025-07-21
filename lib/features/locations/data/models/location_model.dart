
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/location_entity.dart';

part 'location_model.g.dart';

@JsonSerializable()
class LocationModel extends LocationEntity {
  @JsonKey(name: 'user_id', fromJson: _userIdFromJson, toJson: _userIdToJson)
  final int userId;

  const LocationModel({
    required this.userId,
    required double latitude,
    required double longitude,
    required String timestamp,
  }) : super(
    userId: userId,
    latitude: latitude,
    longitude: longitude,
    timestamp: timestamp,
  );

  factory LocationModel.fromJson(Map<String, dynamic> json) => _$LocationModelFromJson(json);

  Map<String, dynamic> toJson() => _$LocationModelToJson(this);

  // Convert LocationEntity to LocationModel
  factory LocationModel.fromEntity(LocationEntity entity) {
    return LocationModel(
      userId: entity.userId,
      latitude: entity.latitude,
      longitude: entity.longitude,
      timestamp: entity.timestamp,
    );
  }

  static int _userIdFromJson(dynamic userId) {
    if (userId is int) return userId;
    if (userId is String) return int.parse(userId);
    throw FormatException('Invalid user_id format: $userId');
  }

  static int _userIdToJson(int userId) => userId;
}