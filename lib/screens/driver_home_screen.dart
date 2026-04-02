import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DriverHomeScreen extends ConsumerWidget {
  const DriverHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Driver Home')),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('ride_requests')
            .where('status', isEqualTo: 'pending')
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const CircularProgressIndicator();
          final requests = snapshot.data!.docs;
          return ListView.builder(
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return ListTile(
                title: Text('Ride Request: ${request['destination']}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.check),
                      onPressed: () async {
                        await FirebaseFirestore.instance
                            .collection('ride_requests')
                            .doc(request.id)
                            .update({
                          'status': 'accepted',
                          'driver_id': FirebaseAuth.instance.currentUser!.uid
                        });
                        // Notify rider via FCM
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => FirebaseFirestore.instance
                          .collection('ride_requests')
                          .doc(request.id)
                          .update({'status': 'rejected'}),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    );
  }
}
