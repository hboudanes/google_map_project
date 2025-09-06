import 'package:google_maps_flutter/google_maps_flutter.dart';

class LocationData {
  final String name;
  final LatLng position;
  final String description;

  LocationData({
    required this.name,
    required this.position,
    required this.description,
  });

  factory LocationData.fromJson(Map<String, dynamic> json) {
    return LocationData(
      name: json['name'] ?? '',
      position: LatLng(
        json['position']['latitude'] ?? 0.0,
        json['position']['longitude'] ?? 0.0,
      ),
      description: json['description'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'position': {
        'latitude': position.latitude,
        'longitude': position.longitude,
      },
      'description': description,
    };
  }

  @override
  String toString() {
    return 'LocationData(name: $name, position: $position, description: $description)';
  }
}

