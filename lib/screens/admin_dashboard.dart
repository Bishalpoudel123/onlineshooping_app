import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});
  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  final _orders =
      FirebaseFirestore.instance.collectionGroup('orders').snapshots();
  final _users = FirebaseFirestore.instance.collection('users').snapshots();

  static DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

  Widget _stat(IconData i, String label, String value, Color c) => Expanded(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Icon(i, color: c),
              const SizedBox(height: 8),
              FittedBox(
                  child: Text(value,
                      style: const TextStyle(
                          fontSize: 22, fontWeight: FontWeight.bold))),
              Text(label, style: const TextStyle(color: Colors.grey)),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _orders,
      builder: (_, o) => StreamBuilder(
        stream: _users,
        builder: (_, u) {
          final err = o.error ?? u.error;
          if (err != null) return Center(child: Text('$err'));
          if (!o.hasData || !u.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final orders = o.data!.docs.map((d) => d.data()).toList();
          final today = _day(DateTime.now());
          double amt(Map<String, dynamic> m) =>
              ((m['amount'] as num?) ?? 0).toDouble();
          DateTime? when(Map<String, dynamic> m) =>
              (m['createdAt'] as Timestamp?)?.toDate();

          final valid = orders.where((m) => m['status'] != 'Cancelled');
          final delivered = orders.where((m) => m['status'] == 'Delivered');
          final pending = orders
              .where((m) => (m['status'] ?? 'Pending') == 'Pending')
              .length;
          final todayCount = orders
              .where((m) => when(m) != null && _day(when(m)!) == today)
              .length;
          final blocked =
              u.data!.docs.where((d) => d.data()['blocked'] == true).length;

          // last 7 days sales (cancelled bahek)
          final days = [
            for (var i = 6; i >= 0; i--) today.subtract(Duration(days: i))
          ];
          final perDay = {for (final d in days) d: 0.0};
          for (final m in valid) {
            final t = when(m);
            if (t != null && perDay.containsKey(_day(t))) {
              perDay[_day(t)] = perDay[_day(t)]! + amt(m);
            }
          }
          final maxV = perDay.values.fold(1.0, (a, b) => b > a ? b : a);

          // top products: "Name x2, Name2 x1"
          final qty = <String, int>{};
          for (final m in valid) {
            for (final part in '${m['items'] ?? ''}'.split(', ')) {
              final r = RegExp(r'^(.+) x(\d+)$').firstMatch(part.trim());
              if (r != null) {
                qty[r[1]!] = (qty[r[1]!] ?? 0) + int.parse(r[2]!);
              }
            }
          }
          final top = qty.entries.toList()
            ..sort((a, b) => b.value.compareTo(a.value));

          return ListView(padding: const EdgeInsets.all(12), children: [
            Row(children: [
              _stat(Icons.today, 'Aaja ko orders', '$todayCount', Colors.blue),
              _stat(Icons.hourglass_top, 'Pending', '$pending', Colors.orange),
            ]),
            Row(children: [
              _stat(
                  Icons.payments,
                  'Delivered sales',
                  'Rs. ${delivered.fold(0.0, (s, m) => s + amt(m)).toStringAsFixed(0)}',
                  Colors.green),
              _stat(Icons.people, 'Users ($blocked blocked)',
                  '${u.data!.docs.length}', Colors.purple),
            ]),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Last 7 days sales',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 150,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            for (final e in perDay.entries)
                              Expanded(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    Text(
                                        e.value == 0
                                            ? ''
                                            : e.value.toStringAsFixed(0),
                                        style: const TextStyle(fontSize: 9)),
                                    Container(
                                      height: 100 * e.value / maxV + 2,
                                      margin: const EdgeInsets.symmetric(
                                          horizontal: 4),
                                      decoration: BoxDecoration(
                                          color: Colors.red,
                                          borderRadius:
                                              BorderRadius.circular(4)),
                                    ),
                                    const SizedBox(height: 4),
                                    Text('${e.key.day}/${e.key.month}',
                                        style: const TextStyle(fontSize: 10)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ]),
              ),
            ),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Top selling products',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                      if (top.isEmpty) const Text('Data chaina'),
                      for (final e in top.take(5))
                        ListTile(
                          dense: true,
                          leading: const Icon(Icons.emoji_events,
                              color: Colors.amber),
                          title: Text(e.key),
                          trailing: Text('${e.value} sold'),
                        ),
                    ]),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
