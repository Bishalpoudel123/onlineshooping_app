import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/product.dart';

class AdminProducts extends StatelessWidget {
  const AdminProducts({super.key});
  CollectionReference<Map<String, dynamic>> get _col =>
      FirebaseFirestore.instance.collection('products');

  Future<void> _save(BuildContext context,
      [DocumentSnapshot<Map<String, dynamic>>? doc]) async {
    final fields = {
      for (final k in ['name', 'price', 'category', 'description', 'image'])
        k: TextEditingController(text: '${doc?.data()?[k] ?? ''}')
    };
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(doc == null ? 'New product' : 'Edit product'),
        content: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (final f in fields.entries)
              TextField(
                  controller: f.value,
                  decoration: InputDecoration(labelText: f.key)),
          ]),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save')),
        ],
      ),
    );
    if (ok != true) return;
    String v(String k) => fields[k]!.text.trim();
    final price = double.tryParse(v('price'));
    if (v('name').isEmpty || price == null || price <= 0) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Name ra valid price halnus')));
      }
      return;
    }
    await (doc?.reference ?? _col.doc()).set(ProductCart(
      name: v('name'),
      price: price,
      category: v('category').isEmpty ? 'General' : v('category'),
      description: v('description'),
      image: v('image'),
    ).toMap());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
          onPressed: () => _save(context), child: const Icon(Icons.add)),
      body: StreamBuilder(
        stream: _col.snapshots(),
        builder: (_, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.data!.docs.isEmpty) {
            return Center(
              child: FilledButton(
                onPressed: () {
                  for (final p in ProductCart.samples) {
                    _col.doc(p.name).set(p.toMap());
                  }
                },
                child: const Text('Load sample products'),
              ),
            );
          }
          return ListView(children: [
            for (final d in snap.data!.docs)
              ListTile(
                title: Text(d.data()['name'] ?? ''),
                subtitle: Text('Rs. ${d.data()['price']}'),
                onTap: () => _save(context, d),
                trailing: IconButton(
                    icon: const Icon(Icons.delete),
                    onPressed: () => d.reference.delete()),
              ),
          ]);
        },
      ),
    );
  }
}
