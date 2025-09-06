import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;
import '../models/location_data.dart';
import '../models/route_response.dart';
import '../models/direction_step.dart';

class LocationRepository {
  static const String googleApiKey = 'AIzaSyBfSykYhLJui6CBFwwQb-m4A4Jy7tz9z5E';
  static const String routesApiUrl = 'https://routes.googleapis.com/directions/v2:computeRoutes';

  // Get current location
  Future<Position?> getCurrentLocation() async {
    try {
      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      throw Exception('Error getting current location: $e');
    }
  }

  // Get directions between two points
  Future<RouteResponse> getDirections(LatLng origin, LatLng destination) async {
    final requestBody = {
      "origin": {
        "location": {
          "latLng": {
            "latitude": origin.latitude,
            "longitude": origin.longitude,
          }
        }
      },
      "destination": {
        "location": {
          "latLng": {
            "latitude": destination.latitude,
            "longitude": destination.longitude,
          }
        }
      },
      "travelMode": "DRIVE",
      "routingPreference": "TRAFFIC_AWARE",
      "computeAlternativeRoutes": false,
      "routeModifiers": {
        "avoidTolls": false,
        "avoidHighways": false,
        "avoidFerries": false
      },
      "languageCode": "en-US",
      "units": "METRIC"
    };

    try {
      final response = await http.post(
        Uri.parse(routesApiUrl),
        headers: {
          'Content-Type': 'application/json',
          'X-Goog-Api-Key': googleApiKey,
          'X-Goog-FieldMask': 'routes.duration,routes.distanceMeters,routes.polyline.encodedPolyline,routes.legs.steps.navigationInstruction.instructions,routes.legs.steps.staticDuration,routes.legs.steps.distanceMeters',
        },
        body: json.encode(requestBody),
      );

      if (response.statusCode != 200) {
        throw Exception('Error fetching directions (${response.statusCode}): ${response.body}');
      }

      final data = json.decode(response.body);

      if (data['error'] != null) {
        String errorMessage = data['error']['message'] ?? 'Unknown API error';
        throw Exception('API Error: $errorMessage');
      }

      if (data['routes'] == null || (data['routes'] as List).isEmpty) {
        throw Exception('No route found between these locations');
      }

      return _parseRouteResponse(data);
    } catch (e) {
      throw Exception('Error getting directions: $e');
    }
  }

  // Parse route response from API
  RouteResponse _parseRouteResponse(Map<String, dynamic> data) {
    final route = data['routes'][0];
    
    // Get polyline from route overview
    final overviewPolyline = route['polyline']['encodedPolyline'] as String;
    
    // Get distance and duration from route
    final distance = route['distanceMeters'] as int;
    final durationString = route['duration'] as String;
    
    // Convert distance to readable format
    final dText = distance > 1000 ? '${(distance / 1000).toStringAsFixed(1)} km' : '$distance m';
    final duration = _parseDuration(durationString);

    // Get navigation instructions from legs
    List<DirectionStep> parsedSteps = [];
    if (route['legs'] != null) {
      final legs = route['legs'] as List;
      for (var leg in legs) {
        if (leg['steps'] != null) {
          final rawSteps = leg['steps'] as List;
          for (var step in rawSteps) {
            final instruction = step['navigationInstruction']?['instructions'] ?? 'Continue';
            final stepDistance = step['distanceMeters'] as int? ?? 0;
            final stepDurationString = step['staticDuration'] ?? '';
            
            final stepDist = stepDistance > 1000 ? '${(stepDistance / 1000).toStringAsFixed(1)} km' : '$stepDistance m';
            final stepDuration = _parseDuration(stepDurationString);
            
            parsedSteps.add(DirectionStep(
              instruction: instruction,
              distance: stepDist,
              duration: stepDuration,
            ));
          }
        }
      }
    }
    
    // If no detailed steps, create basic ones
    if (parsedSteps.isEmpty) {
      parsedSteps = [
        DirectionStep(
          instruction: 'Head towards destination',
          distance: dText,
          duration: duration,
        ),
        DirectionStep(
          instruction: 'Arrive at destination',
          distance: '0 m',
          duration: '0s',
        ),
      ];
    }

    final points = _decodePolyline(overviewPolyline);

    return RouteResponse(
      distance: dText,
      duration: duration,
      steps: parsedSteps,
      polylinePoints: points,
    );
  }

  // Parse ISO 8601 duration format (PT15M30S) to readable format
  String _parseDuration(String duration) {
    if (duration.isEmpty) return '';
    
    // Remove PT prefix if present
    String cleanDuration = duration.replaceFirst('PT', '');
    
    // Extract hours, minutes, seconds using RegExp
    final regex = RegExp(r'(?:(\d+)H)?(?:(\d+)M)?(?:(\d+(?:\.\d+)?)S)?');
    final match = regex.firstMatch(cleanDuration);
    
    if (match == null) return duration;
    
    final hours = int.tryParse(match.group(1) ?? '0') ?? 0;
    final minutes = int.tryParse(match.group(2) ?? '0') ?? 0;
    final seconds = double.tryParse(match.group(3) ?? '0') ?? 0;
    
    List<String> parts = [];
    if (hours > 0) parts.add('${hours}h');
    if (minutes > 0) parts.add('${minutes}m');
    if (seconds > 0 && parts.isEmpty) parts.add('${seconds.round()}s');
    
    return parts.isNotEmpty ? parts.join(' ') : duration;
  }

  // Polyline decoder (standard algorithm)
  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> poly = [];
    int index = 0, len = encoded.length;
    int lat = 0, lng = 0;

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0) ? ~(result >> 1) : (result >> 1);
      lng += dlng;

      final point = LatLng(lat / 1e5, lng / 1e5);
      poly.add(point);
    }

    return poly;
  }

  // Calculate distance between two points
  double calculateDistance(LatLng point1, LatLng point2) {
    return Geolocator.distanceBetween(
      point1.latitude,
      point1.longitude,
      point2.latitude,
      point2.longitude,
    );
  }

  // Get fixed locations data
  List<LocationData> getFixedLocations() {
    return [
      LocationData(
        name: "Central Park",
        position: LatLng(40.785091, -73.968285),
        description: "Famous park in Manhattan",
      ),
      LocationData(
        name: "Times Square",
        position: LatLng(40.758896, -73.985130),
        description: "Commercial intersection",
      ),
      LocationData(
        name: "Statue of Liberty",
        position: LatLng(40.689247, -74.044502),
        description: "Iconic landmark",
      ),
      LocationData(
        name: "Brooklyn Bridge",
        position: LatLng(40.706086, -73.996864),
        description: "Historic bridge",
      ),
      LocationData(
        name: "Empire State Building",
        position: LatLng(40.748817, -73.985428),
        description: "Skyscraper in Midtown",
      ),
      LocationData(
        name: "One World Trade Center",
        position: LatLng(40.713000, -74.013169),
        description: "Freedom Tower",
      ),
      LocationData(
        name: "High Line",
        position: LatLng(40.747925, -74.004764),
        description: "Elevated linear park",
      ),
      LocationData(
        name: "Yankee Stadium",
        position: LatLng(40.829643, -73.926175),
        description: "Baseball stadium",
      ),
      LocationData(
        name: "Coney Island",
        position: LatLng(40.574729, -73.986480),
        description: "Beachfront neighborhood",
      ),
      LocationData(
        name: "Central Terminal",
        position: LatLng(40.752726, -73.977229),
        description: "Grand Central Terminal",
      ),
    ];
  }
}
