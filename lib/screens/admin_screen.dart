import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'admin_dashboard.dart';
import 'admin_products.dart';
import 'admin_users.dart';

class AdminScreen extends StatelessWidget {
  const AdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: _Header(),
        body: TabBarView(children: [
          AdminDashboard(),
          _Orders(),
          AdminProducts(),
          AdminUsers()
        ]),
      ),
    );
  }
}

class _Header extends StatelessWidget implements PreferredSizeWidget {
  const _Header();
  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight + 72);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: const Text('Admin Dashboard'),
      backgroundColor: Colors.red,
      foregroundColor: Colors.white,
      bottom: const TabBar(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
        tabs: [
          Tab(icon: Icon(Icons.dashboard), text: 'Home'),
          Tab(icon: Icon(Icons.receipt_long), text: 'Orders'),
          Tab(icon: Icon(Icons.inventory_2), text: 'Products'),
          Tab(icon: Icon(Icons.people), text: 'Users'),
        ],
      ),
    );
  }
}

class _Orders extends StatefulWidget {
  const _Orders();
  @override
  State<_Orders> createState() => _OrdersState();
}

class _OrdersState extends State<_Orders> {
  static const _colors = {
    'Pending': Colors.orange,
    'Confirmed': Colors.blue,
    'Shipped': Colors.purple,
    'Delivered': Colors.green,
    'Cancelled': Colors.red,
  };
  final _stream =
      FirebaseFirestore.instance.collectionGroup('orders').snapshots();
  String _filter = 'All';
  String _q = '';

  String _status(Map<String, dynamic> m) =>
      _colors.containsKey(m['status']) ? m['status'] : 'Pending';

  int _time(Map<String, dynamic> m) =>
      (m['createdAt'] as Timestamp?)?.millisecondsSinceEpoch ??
      DateTime.now().millisecondsSinceEpoch;

  Widget _stat(String label, String value, Color color) => Expanded(
        child: Card(
          color: color.withValues(alpha: 0.12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(children: [
              FittedBox(
                child: Text(value,
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: color)),
              ),
              Text(label),
            ]),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: _stream,
      builder: (_, snap) {
        if (snap.hasError) return Center(child: Text('${snap.error}'));
        if (!snap.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final docs = snap.data!.docs.toList()
          ..sort((a, b) => _time(b.data()).compareTo(_time(a.data())));
        final pending =
            docs.where((d) => _status(d.data()) == 'Pending').length;
        final sales = docs
            .where((d) => _status(d.data()) == 'Delivered')
            .fold(0.0, (s, d) => s + ((d.data()['amount'] as num?) ?? 0));
        final shown = docs.where((d) =>
            (_filter == 'All' || _status(d.data()) == _filter) &&
            '${d.data()['items']} ${d.data()['address']} ${d.data()['phone']}'
                .toLowerCase()
                .contains(_q));
        return ListView(padding: const EdgeInsets.all(12), children: [
          Row(children: [
            _stat('Orders', '${docs.length}', Colors.blue),
            _stat('Pending', '$pending', Colors.orange),
            _stat('Sales (Rs.)', sales.toStringAsFixed(0), Colors.green),
          ]),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
                hintText: 'Phone, address wa item search',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder()),
            onChanged: (v) => setState(() => _q = v.toLowerCase()),
          ),
          const SizedBox(height: 8),
          Wrap(spacing: 8, runSpacing: 4, children: [
            for (final f in ['All', ..._colors.keys])
              ChoiceChip(
                label: Text(f),
                selected: _filter == f,
                onSelected: (_) => setState(() => _filter = f),
              ),
          ]),
          const SizedBox(height: 8),
          if (shown.isEmpty)
            const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: Text('No orders'))),
          for (final d in shown) _order(d),
        ]);
      },
    );
  }

  Widget _order(QueryDocumentSnapshot<Map<String, dynamic>> d) {
    final m = d.data();
    final status = _status(m);
    final t = (m['createdAt'] as Timestamp?)?.toDate();
    return Card(
      child: InkWell(
        onLongPress: () {
          Clipboard.setData(ClipboardData(text: '${m['phone'] ?? ''}'));
          ScaffoldMessenger.of(context)
              .showSnackBar(const SnackBar(content: Text('Phone copied')));
        },
        child: Padding(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('${m['items'] ?? ''}',
                style:
                    const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text('Address: ${m['address'] ?? '-'}'),
            Text('Phone: ${m['phone'] ?? '-'}   (long-press = copy)'),
            if (t != null)
              Text(
                  '${t.day}/${t.month}/${t.year}  ${t.hour}:${t.minute.toString().padLeft(2, '0')}',
                  style: const TextStyle(color: Colors.grey)),
            const Divider(),
            Row(children: [
              Text('Rs. ${m['amount'] ?? 0}',
                  style: const TextStyle(fontSize: 16, color: Colors.green)),
              const Spacer(),
              Icon(Icons.circle, size: 12, color: _colors[status]),
              const SizedBox(width: 8),
              DropdownButton<String>(
                value: status,
                underline: const SizedBox.shrink(),
                items: [
                  for (final s in _colors.keys)
                    DropdownMenuItem(value: s, child: Text(s))
                ],
                onChanged: (s) => d.reference.update({'status': s}),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
