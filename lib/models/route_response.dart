import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'direction_step.dart';

class RouteResponse {
  final String distance;
  final String duration;
  final List<DirectionStep> steps;
  final List<LatLng> polylinePoints;

  RouteResponse({
    required this.distance,
    required this.duration,
    required this.steps,
    required this.polylinePoints,
  });
}
