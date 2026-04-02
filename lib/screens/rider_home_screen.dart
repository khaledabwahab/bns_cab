import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../providers/app_providers.dart';

class LocationNotifier extends Notifier<LatLng?> {
  @override
  LatLng? build() => null;

  void setLocation(LatLng? value) {
    state = value;
  }
}

class DestinationNotifier extends Notifier<LatLng?> {
  @override
  LatLng? build() => null;

  void setDestination(LatLng? value) {
    state = value;
  }
}

class PolylineNotifier extends Notifier<List<LatLng>> {
  @override
  List<LatLng> build() => <LatLng>[];

  void setPolyline(List<LatLng> value) {
    state = value;
  }
}

class DistanceNotifier extends Notifier<double?> {
  @override
  double? build() => null;

  void setDistance(double? value) {
    state = value;
  }
}

class DurationNotifier extends Notifier<int?> {
  @override
  int? build() => null;

  void setDuration(int? value) {
    state = value;
  }
}

final locationProvider = NotifierProvider<LocationNotifier, LatLng?>(
  LocationNotifier.new,
);
final destinationProvider = NotifierProvider<DestinationNotifier, LatLng?>(
  DestinationNotifier.new,
);
final polylineProvider = NotifierProvider<PolylineNotifier, List<LatLng>>(
  PolylineNotifier.new,
);
final distanceProvider = NotifierProvider<DistanceNotifier, double?>(
  DistanceNotifier.new,
);
final durationProvider = NotifierProvider<DurationNotifier, int?>(
  DurationNotifier.new,
);

class RiderHomeScreen extends ConsumerWidget {
  const RiderHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    GoogleMapController? mapController;
    final destinationController = TextEditingController();

    Future<void> getCurrentLocation() async {
      final loc = ref.read(locationServiceProvider);
      final permitted = await loc.ensurePermissions();
      if (!permitted) return;
      final position = await loc.getCurrentPosition();
      final current = LatLng(position.latitude, position.longitude);
      ref.read(locationProvider.notifier).setLocation(current);
      mapController?.animateCamera(CameraUpdate.newLatLngZoom(current, 15));
    }

    Future<void> computeRoute(LatLng origin, LatLng dest) async {
      final directions = ref.read(directionsServiceProvider);
      final route = await directions.getRoute(
        originLat: origin.latitude,
        originLng: origin.longitude,
        destLat: dest.latitude,
        destLng: dest.longitude,
      );
      if (route == null) return;
      ref
          .read(polylineProvider.notifier)
          .setPolyline(
            route.polylinePoints.map((e) => LatLng(e[0], e[1])).toList(),
          );
      ref.read(distanceProvider.notifier).setDistance(route.distanceMeters);
      ref.read(durationProvider.notifier).setDuration(route.durationSeconds);
    }

    Future<void> requestRide() async {
      final user = FirebaseAuth.instance.currentUser!;
      final start = ref.read(locationProvider);
      final dest = ref.read(destinationProvider);
      final distance = ref.read(distanceProvider);
      final duration = ref.read(durationProvider);
      if (start != null && dest != null) {
        await FirebaseFirestore.instance.collection('ride_requests').add({
          'rider_id': user.uid,
          'start_location': GeoPoint(start.latitude, start.longitude),
          'destination_location': GeoPoint(dest.latitude, dest.longitude),
          'destination': destinationController.text,
          'distance_meters': distance,
          'duration_seconds': duration,
          'status': 'pending',
          'timestamp': FieldValue.serverTimestamp(),
        });
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Rider Home')),
      body: Column(
        children: [
          Expanded(
            child: Consumer(
              builder: (context, ref, _) {
                final current = ref.watch(locationProvider);
                final dest = ref.watch(destinationProvider);
                final polyline = ref.watch(polylineProvider);
                final polylines = <Polyline>{};
                if (polyline.isNotEmpty) {
                  polylines.add(
                    Polyline(
                      polylineId: const PolylineId('route'),
                      points: polyline,
                      color: Colors.blue,
                      width: 5,
                    ),
                  );
                }
                final markers = <Marker>{};
                if (current != null) {
                  markers.add(
                    Marker(
                      markerId: const MarkerId('origin'),
                      position: current,
                    ),
                  );
                }
                if (dest != null) {
                  markers.add(
                    Marker(markerId: const MarkerId('dest'), position: dest),
                  );
                }
                return GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: current ?? const LatLng(0, 0),
                    zoom: current != null ? 15 : 2,
                  ),
                  onMapCreated: (controller) => mapController = controller,
                  myLocationEnabled: true,
                  markers: markers,
                  polylines: polylines,
                  onTap: (latLng) async {
                    ref
                        .read(destinationProvider.notifier)
                        .setDestination(latLng);
                    final start = ref.read(locationProvider);
                    if (start != null) {
                      await computeRoute(start, latLng);
                    }
                  },
                );
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                TextField(
                  controller: destinationController,
                  decoration: const InputDecoration(
                    labelText: 'Destination (tap on map)',
                  ),
                ),
                ElevatedButton(
                  onPressed: getCurrentLocation,
                  child: const Text('Get Location'),
                ),
                Consumer(
                  builder: (context, ref, _) {
                    final distance = ref.watch(distanceProvider);
                    final duration = ref.watch(durationProvider);
                    final hasRoute = distance != null && duration != null;
                    return Column(
                      children: [
                        if (hasRoute)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Text(
                              'Distance: ${(distance / 1000).toStringAsFixed(2)} km • ETA: ${(duration / 60).toStringAsFixed(0)} min',
                            ),
                          ),
                        ElevatedButton(
                          onPressed: hasRoute ? requestRide : null,
                          child: const Text('Request Ride'),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
