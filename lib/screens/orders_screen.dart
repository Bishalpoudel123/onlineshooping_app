import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OrdersScreen extends StatelessWidget {
  const OrdersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return Scaffold(
      appBar: AppBar(title: const Text('My Orders')),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection('users/$uid/orders')
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (_, snap) {
          if (snap.hasError) return Center(child: Text('${snap.error}'));
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.data!.docs.isEmpty) {
            return const Center(child: Text('No orders yet'));
          }
          return ListView(children: [
            for (final d in snap.data!.docs)
              ListTile(
                title: Text(d['items']),
                subtitle: Text(
                    'Rs. ${(d['amount'] as num).toStringAsFixed(2)}  •  ${d.data()['status'] ?? 'Pending'}'),
              ),
          ]);
        },
      ),
    );
  }
}
