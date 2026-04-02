import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class PaymentScreen extends StatelessWidget {
  const PaymentScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    String paymentMethod = 'Cash';

    return Scaffold(
      appBar: AppBar(title: const Text('Payment Method')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            DropdownButton<String>(
              value: paymentMethod,
              items: ['Cash', 'Online'].map((String value) {
                return DropdownMenuItem<String>(value: value, child: Text(value));
              }).toList(),
              onChanged: (value) => paymentMethod = value!,
            ),
            ElevatedButton(
              onPressed: () async {
                await FirebaseFirestore.instance
                    .collection('users')
                    .doc(user.uid)
                    .update({'payment_method': paymentMethod});
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment method updated')));
              },
              child: const Text('Save Payment Method'),
            ),
          ],
        ),
      ),
    );
  }
}