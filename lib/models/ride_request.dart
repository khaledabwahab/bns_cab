import 'package:cloud_firestore/cloud_firestore.dart';

class RideRequest {
  final String id;
  final String riderId;
  final String? driverId;
  final GeoPoint startLocation;
  final GeoPoint? destinationLocation;
  final String destinationAddress;
  final String
      status; // pending, accepted, enroute, completed, cancelled, rejected
  final DateTime? timestamp;
  final double? distanceMeters;
  final int? durationSeconds;

  const RideRequest({
    required this.id,
    required this.riderId,
    required this.startLocation,
    required this.destinationAddress,
    required this.status,
    this.driverId,
    this.destinationLocation,
    this.timestamp,
    this.distanceMeters,
    this.durationSeconds,
  });

  factory RideRequest.fromDoc(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return RideRequest(
      id: doc.id,
      riderId: data['rider_id'] as String,
      driverId: data['driver_id'] as String?,
      startLocation: data['start_location'] as GeoPoint,
      destinationLocation: data['destination_location'] as GeoPoint?,
      destinationAddress: data['destination'] as String? ?? '',
      status: data['status'] as String? ?? 'pending',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate(),
      distanceMeters: (data['distance_meters'] as num?)?.toDouble(),
      durationSeconds: (data['duration_seconds'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'rider_id': riderId,
      if (driverId != null) 'driver_id': driverId,
      'start_location': startLocation,
      'destination_location': destinationLocation,
      'destination': destinationAddress,
      'status': status,
      if (timestamp != null) 'timestamp': Timestamp.fromDate(timestamp!),
      if (distanceMeters != null) 'distance_meters': distanceMeters,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
    };
  }
}
