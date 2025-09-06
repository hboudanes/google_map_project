import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../controllers/map_controller.dart';

class MapScreen extends StatelessWidget {
  const MapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final MapController controller = Get.put(MapController());

    return Scaffold(
      appBar: AppBar(
        title: const Text('Maps Navigator'),
        backgroundColor: Colors.blue,
        elevation: 2,
        actions: [
          IconButton(
            icon: const Icon(Icons.my_location),
            onPressed: controller.getCurrentLocation,
            tooltip: 'Get Current Location',
          ),
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: controller.clearRoutes,
            tooltip: 'Clear Routes',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.currentPosition.value == null) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Getting your location...',
                  style: TextStyle(fontSize: 16),
                ),
              ],
            ),
          );
        }

        return GoogleMap(
          onMapCreated: (GoogleMapController mapController) {
            controller.addMarkersToMap();
          },
          initialCameraPosition: CameraPosition(
            target: LatLng(
              controller.currentPosition.value!.latitude,
              controller.currentPosition.value!.longitude,
            ),
            zoom: 12.0,
          ),
          markers: controller.markers,
          polylines: controller.polylines,
          myLocationEnabled: true,
          myLocationButtonEnabled: false,
          mapType: MapType.normal,
          zoomControlsEnabled: true,
          onLongPress: controller.onMapLongPress,
        );
      }),
      floatingActionButton: Obx(() {
        return FloatingActionButton.extended(
          onPressed: controller.closestLocation.value != null
              ? () => controller.showRouteToLocation(controller.closestLocation.value!)
              : null,
          label: const Text('Closest Route'),
          icon: const Icon(Icons.navigation),
          backgroundColor: Colors.blue,
        );
      }),
    );
  }
}
