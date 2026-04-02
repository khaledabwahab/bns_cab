import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class RideService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Stream<QuerySnapshot> streamPendingRequests() {
    return _db
        .collection('ride_requests')
        .where('status', isEqualTo: 'pending')
        .orderBy('timestamp', descending: true)
        .snapshots();
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> streamRide(String rideId) {
    return _db.collection('ride_requests').doc(rideId).snapshots();
  }

  Future<void> acceptRide(String requestId) async {
    await _db.collection('ride_requests').doc(requestId).update({
      'status': 'accepted',
      'driver_id': _auth.currentUser!.uid,
      'accepted_at': FieldValue.serverTimestamp(),
    });
  }

  Future<void> rejectRide(String requestId) async {
    await _db.collection('ride_requests').doc(requestId).update({
      'status': 'rejected',
    });
  }

  Future<void> updateDriverLocation(
    String rideId,
    double lat,
    double lng,
  ) async {
    await _db.collection('ride_requests').doc(rideId).set({
      'driver_location': GeoPoint(lat, lng),
      'updated_at': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> startEnroute(String rideId) async {
    await _db.collection('ride_requests').doc(rideId).update({
      'status': 'enroute',
    });
  }

  Future<void> completeRide(String rideId) async {
    await _db.collection('ride_requests').doc(rideId).update({
      'status': 'completed',
      'completed_at': FieldValue.serverTimestamp(),
    });
  }
}
