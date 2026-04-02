import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';
import '../services/location_service.dart';
import '../services/directions_service.dart';
import '../services/ride_service.dart';
import '../services/notification_service.dart';

final authServiceProvider = Provider<AuthService>((ref) => AuthService());
final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);
final directionsServiceProvider = Provider<DirectionsService>(
  (ref) => DirectionsService(),
);
final rideServiceProvider = Provider<RideService>((ref) => RideService());
final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(),
);

final firebaseUserProvider = StreamProvider<User?>((ref) {
  final auth = ref.read(authServiceProvider);
  return auth.authStateChanges();
});
