import 'waypoint_model.dart';

class LocationModel {
  final String id;
  final String sectionId;
  final String sectionName;
  final String name;
  final String buildingFloor;
  final String roomDescription;
  final double latitude;
  final double longitude;
  final List<WaypointModel> routeWaypoints;
  final List<String> directionSteps;
  final String? teacherName;
  final List<String> searchKeywords;

  LocationModel({
    required this.id,
    required this.sectionId,
    required this.sectionName,
    required this.name,
    required this.buildingFloor,
    required this.roomDescription,
    required this.latitude,
    required this.longitude,
    required this.routeWaypoints,
    required this.directionSteps,
    this.teacherName,
    this.searchKeywords = const [],
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sectionId': sectionId,
      'sectionName': sectionName,
      'name': name,
      'buildingFloor': buildingFloor,
      'roomDescription': roomDescription,
      'latitude': latitude,
      'longitude': longitude,
      'routeWaypoints': routeWaypoints.map((w) => w.toMap()).toList(),
      'directionSteps': directionSteps,
      'teacherName': teacherName ?? '',
      'searchKeywords': searchKeywords,
    };
  }

  factory LocationModel.fromMap(Map<String, dynamic> map, String docId) {
    List<WaypointModel> waypoints = [];
    if (map['routeWaypoints'] is List) {
      waypoints = (map['routeWaypoints'] as List)
          .whereType<Map>()
          .map((item) => WaypointModel.fromMap(Map<String, dynamic>.from(item)))
          .toList();
    }

    List<String> directions = [];
    if (map['directionSteps'] is List) {
      directions = (map['directionSteps'] as List)
          .map((item) => item.toString())
          .toList();
    }

    List<String> keywords = [];
    if (map['searchKeywords'] is List) {
      keywords = (map['searchKeywords'] as List)
          .map((item) => item.toString())
          .toList();
    }

    return LocationModel(
      id: docId.isNotEmpty ? docId : (map['id'] as String? ?? ''),
      sectionId: map['sectionId'] as String? ?? '',
      sectionName: map['sectionName'] as String? ?? '',
      name: map['name'] as String? ?? '',
      buildingFloor: map['buildingFloor'] as String? ?? '',
      roomDescription: map['roomDescription'] as String? ?? '',
      latitude: (map['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['longitude'] as num?)?.toDouble() ?? 0.0,
      routeWaypoints: waypoints,
      directionSteps: directions,
      teacherName: map['teacherName'] as String?,
      searchKeywords: keywords,
    );
  }

  LocationModel copyWith({
    String? id,
    String? sectionId,
    String? sectionName,
    String? name,
    String? buildingFloor,
    String? roomDescription,
    double? latitude,
    double? longitude,
    List<WaypointModel>? routeWaypoints,
    List<String>? directionSteps,
    String? teacherName,
    List<String>? searchKeywords,
  }) {
    return LocationModel(
      id: id ?? this.id,
      sectionId: sectionId ?? this.sectionId,
      sectionName: sectionName ?? this.sectionName,
      name: name ?? this.name,
      buildingFloor: buildingFloor ?? this.buildingFloor,
      roomDescription: roomDescription ?? this.roomDescription,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      routeWaypoints: routeWaypoints ?? this.routeWaypoints,
      directionSteps: directionSteps ?? this.directionSteps,
      teacherName: teacherName ?? this.teacherName,
      searchKeywords: searchKeywords ?? this.searchKeywords,
    );
  }
}
