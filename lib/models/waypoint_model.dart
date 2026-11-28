class WaypointModel {
  final double lat;
  final double lng;
  final String? label;

  WaypointModel({required this.lat, required this.lng, this.label});

  Map<String, dynamic> toMap() {
    return {'lat': lat, 'lng': lng, if (label != null) 'label': label};
  }

  factory WaypointModel.fromMap(Map<String, dynamic> map) {
    return WaypointModel(
      lat: (map['lat'] as num?)?.toDouble() ?? 0.0,
      lng: (map['lng'] as num?)?.toDouble() ?? 0.0,
      label: map['label'] as String?,
    );
  }
}
