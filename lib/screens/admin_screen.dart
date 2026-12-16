import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'admin_products.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});
  static const _steps = ['Pending', 'Confirmed', 'Shipped', 'Delivered', 'Cancelled'];

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Admin Dashboard'),
          bottom: const TabBar(tabs: [Tab(text: 'Orders'), Tab(text: 'Products')]),
        ),
        body: TabBarView(children: [
          _orders(),
          const AdminProducts(),
        ]),
      ),
    );
  }

  Widget _orders() {
    return StreamBuilder(
        stream: FirebaseFirestore.instance.collectionGroup('orders').snapshots(),
        builder: (_, snap) {
          if (snap.hasError) return Center(child: Text('${snap.error}'));
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final docs = snap.data!.docs;
          final sales = docs
              .where((d) => d.data()['status'] == 'Delivered')
              .fold(0.0, (s, d) => s + (d['amount'] as num));
          return ListView(children: [
            ListTile(
              title: Text('Orders: ${docs.length}'),
              subtitle: Text('Delivered sales: Rs. ${sales.toStringAsFixed(2)}'),
            ),
            for (final d in docs)
              Card(
                child: ListTile(
                  title: Text(d['items']),
                  subtitle: Text(
                      'Rs. ${d['amount']}\n${d.data()['address'] ?? ''}  ${d.data()['phone'] ?? ''}'),
                  trailing: DropdownButton<String>(
                    value: _steps.contains(d.data()['status'])
                        ? d['status']
                        : 'Pending',
                    items: [
                      for (final s in _steps)
                        DropdownMenuItem(value: s, child: Text(s))
                    ],
                    onChanged: (s) => d.reference.update({'status': s}),
                  ),
                ),
              ),
          ]);
        },
    );
  }
}
