import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/location_data.dart';
import '../models/route_response.dart';
import '../repositories/location_repository.dart';

class MapController extends GetxController {
  final LocationRepository _locationRepository = LocationRepository();

  // Observable variables
  final Rx<Position?> currentPosition = Rx<Position?>(null);
  final RxSet<Marker> markers = <Marker>{}.obs;
  final RxSet<Polyline> polylines = <Polyline>{}.obs;
  final Rx<LocationData?> closestLocation = Rx<LocationData?>(null);
  final Rx<LocationData?> farthestLocation = Rx<LocationData?>(null);
  final Rx<Marker?> destinationMarker = Rx<Marker?>(null);
  final Rx<RouteResponse?> currentRoute = Rx<RouteResponse?>(null);
  final RxBool isLoading = false.obs;
  final RxString errorMessage = ''.obs;

  // Fixed locations
  late final List<LocationData> fixedLocations;

  @override
  void onInit() {
    super.onInit();
    fixedLocations = _locationRepository.getFixedLocations();
    _requestLocationPermission();
  }

  // Request location permission
  Future<void> _requestLocationPermission() async {
    try {
      var status = await Permission.location.request();
      if (status == PermissionStatus.granted) {
        await getCurrentLocation();
      } else {
        _showPermissionDeniedDialog();
      }
    } catch (e) {
      errorMessage.value = 'Error requesting location permission: $e';
    }
  }

  // Show permission denied dialog
  void _showPermissionDeniedDialog() {
    Get.dialog(
      AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'Please enable location permission to use this feature.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              _requestLocationPermission();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // Get current location
  Future<void> getCurrentLocation() async {
    try {
      isLoading.value = true;
      errorMessage.value = '';
      
      final position = await _locationRepository.getCurrentLocation();
      currentPosition.value = position;
      
      addMarkersToMap();
      _findClosestAndFarthestLocations();
      _showLocationSnackbar();
      
      isLoading.value = false;
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Error getting location: $e';
      Get.snackbar('Error', errorMessage.value);
    }
  }

  // Add markers to map
  void addMarkersToMap() {
    markers.clear();

    // Add current location marker
    if (currentPosition.value != null) {
      markers.add(
        Marker(
          markerId: const MarkerId('current_location'),
          position: LatLng(
            currentPosition.value!.latitude,
            currentPosition.value!.longitude,
          ),
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueBlue),
          infoWindow: const InfoWindow(
            title: 'Your Location',
            snippet: 'Current Position',
          ),
        ),
      );
    }

    // Add fixed location markers
    for (int i = 0; i < fixedLocations.length; i++) {
      markers.add(
        Marker(
          markerId: MarkerId('location_$i'),
          position: fixedLocations[i].position,
          icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
          infoWindow: InfoWindow(
            title: fixedLocations[i].name,
            snippet: fixedLocations[i].description,
          ),
          onTap: () => showRouteToLocation(fixedLocations[i]),
        ),
      );
    }

    // Add destination marker if present
    if (destinationMarker.value != null) {
      markers.add(destinationMarker.value!);
    }
  }

  // Find closest and farthest locations
  void _findClosestAndFarthestLocations() {
    if (currentPosition.value == null) return;

    double minDistance = double.infinity;
    double maxDistance = 0;

    for (LocationData location in fixedLocations) {
      double distance = _locationRepository.calculateDistance(
        LatLng(currentPosition.value!.latitude, currentPosition.value!.longitude),
        location.position,
      );

      if (distance < minDistance) {
        minDistance = distance;
        closestLocation.value = location;
      }

      if (distance > maxDistance) {
        maxDistance = distance;
        farthestLocation.value = location;
      }
    }
  }

  // Show location snackbar
  void _showLocationSnackbar() {
    if (closestLocation.value != null && farthestLocation.value != null) {
      double closestDistance = _locationRepository.calculateDistance(
        LatLng(currentPosition.value!.latitude, currentPosition.value!.longitude),
        closestLocation.value!.position,
      );

      double farthestDistance = _locationRepository.calculateDistance(
        LatLng(currentPosition.value!.latitude, currentPosition.value!.longitude),
        farthestLocation.value!.position,
      );

      Get.snackbar(
        'Location Info',
        '📍 Closest: ${closestLocation.value!.name} (${(closestDistance / 1000).toStringAsFixed(2)} km)\n📍 Farthest: ${farthestLocation.value!.name} (${(farthestDistance / 1000).toStringAsFixed(2)} km)',
        duration: const Duration(seconds: 5),
        snackPosition: SnackPosition.BOTTOM,
        mainButton: TextButton(
          onPressed: () => showRouteToLocation(closestLocation.value!),
          child: const Text('Route to Closest'),
        ),
      );
    }
  }

  // Show route to location
  Future<void> showRouteToLocation(LocationData destination) async {
    if (currentPosition.value == null) {
      Get.snackbar('Error', 'Current location not available');
      return;
    }

    try {
      isLoading.value = true;
      errorMessage.value = '';

      final origin = LatLng(
        currentPosition.value!.latitude,
        currentPosition.value!.longitude,
      );

      final routeResponse = await _locationRepository.getDirections(origin, destination.position);
      currentRoute.value = routeResponse;

      // Update polylines
    
      Set<Polyline> p = <Polyline>{};
      p.add(
        Polyline(
          polylineId: const PolylineId('directions'),
          points: routeResponse.polylinePoints,
          color: Colors.blue,
          width: 6,
        ),
      );
      polylines.value = p;
      Get.forceAppUpdate();
      isLoading.value = false;
      _showDirectionsBottomSheet();
    } catch (e) {
      isLoading.value = false;
      errorMessage.value = 'Error getting directions: $e';
      Get.snackbar('Error', errorMessage.value);
    }
  }

  // Handle map long press
  void onMapLongPress(LatLng position) {
    destinationMarker.value = Marker(
      markerId: const MarkerId('destination'),
      position: position,
      icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen),
      infoWindow: const InfoWindow(title: 'Destination'),
      onTap: () {
        if (currentPosition.value != null) {
          showRouteToLocation(LocationData(
            name: 'Custom Destination',
            position: position,
            description: 'Long press destination',
          ));
        }
      },
    );
    addMarkersToMap();

    // Request and draw route
    if (currentPosition.value != null) {
      showRouteToLocation(LocationData(
        name: 'Custom Destination',
        position: position,
        description: 'Long press destination',
      ));
    }
  }

  // Show directions bottom sheet
  void _showDirectionsBottomSheet() {
    if (currentRoute.value == null) return;

    Get.bottomSheet(
      backgroundColor: Colors.white,
      FractionallySizedBox(
        heightFactor: 0.55,
        
        child: Column(
          children: [
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(3),
              ),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  const Icon(Icons.directions, size: 28, color: Colors.blue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentRoute.value!.distance,
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(currentRoute.value!.duration),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => Get.back(),
                    child: const Text('Close'),
                  )
                ],
              ),
            ),
            const Divider(),
            Expanded(
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                itemCount: currentRoute.value!.steps.length,
                separatorBuilder: (_, __) => const Divider(),
                itemBuilder: (context, i) {
                  final step = currentRoute.value!.steps[i];
                  return ListTile(
                    leading: CircleAvatar(child: Text('${i + 1}')),
                    title: Text(step.instruction),
                    subtitle: Text('${step.distance} • ${step.duration}'),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      isScrollControlled: true,
    );
  }

  // Clear routes
  void clearRoutes() {
    polylines.clear();
    destinationMarker.value = null;
    currentRoute.value = null;
    addMarkersToMap();
  }

  // Fit map to route
  void fitMapToRoute(List<LatLng> points, GoogleMapController controller) {
    if (points.isEmpty) return;

    double minLat = points.first.latitude;
    double maxLat = points.first.latitude;
    double minLng = points.first.longitude;
    double maxLng = points.first.longitude;

    for (LatLng point in points) {
      minLat = math.min(minLat, point.latitude);
      maxLat = math.max(maxLat, point.latitude);
      minLng = math.min(minLng, point.longitude);
      maxLng = math.max(maxLng, point.longitude);
    }

    final bounds = LatLngBounds(
      southwest: LatLng(minLat, minLng),
      northeast: LatLng(maxLat, maxLng),
    );

    controller.animateCamera(CameraUpdate.newLatLngBounds(bounds, 80.0));
  }
}
