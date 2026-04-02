import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RideRatingScreen extends StatelessWidget {
  final String rideId;
  const RideRatingScreen({super.key, required this.rideId});

  @override
  Widget build(BuildContext context) {
    final commentController = TextEditingController();
    double rating = 0;

    return Scaffold(
      appBar: AppBar(title: const Text('Rate Ride')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            RatingBar.builder(
              initialRating: 0,
              minRating: 1,
              direction: Axis.horizontal,
              allowHalfRating: true,
              itemCount: 5,
              itemBuilder: (context, _) => const Icon(Icons.star, color: Colors.amber),
              onRatingUpdate: (value) => rating = value,
            ),
            TextField(controller: commentController, decoration: const InputDecoration(labelText: 'Comments')),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance.collection('ratings').add({
                  'ride_id': rideId,
                  'rating': rating,
                  'comment': commentController.text,
                  'timestamp': FieldValue.serverTimestamp(),
                });
                Navigator.pop(context);
              },
              child: const Text('Submit Rating'),
            ),
          ],
        ),
      ),
    );
  }
}