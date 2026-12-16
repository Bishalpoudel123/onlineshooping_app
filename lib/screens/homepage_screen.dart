import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/cart_store.dart';
import '../models/product.dart';
import '../widgets/producd_card.dart';
import 'detail_screen.dart';

class HomepageScreen extends StatefulWidget {
  const HomepageScreen({super.key});
  @override
  State<HomepageScreen> createState() => _HomepageScreenState();
}

class _HomepageScreenState extends State<HomepageScreen> {
  String _query = '';
  bool _lowFirst = true;
  String _category = 'All';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('Products'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          actions: [
            IconButton(
                tooltip: 'Sort by price',
                icon: Icon(_lowFirst ? Icons.arrow_upward : Icons.arrow_downward),
                onPressed: () => setState(() => _lowFirst = !_lowFirst)),
          ]),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            decoration: const InputDecoration(
                hintText: 'Search',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder()),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: StreamBuilder(
            stream: FirebaseFirestore.instance.collection('products').snapshots(),
            builder: (context, snap) {
              if (snap.hasError) return Center(child: Text('${snap.error}'));
              if (!snap.hasData) {
                return const Center(child: CircularProgressIndicator());
              }
              final all = snap.data!.docs
                  .map((d) => ProductCart.fromMap(d.id, d.data()))
                  .toList();
              final list = all
                  .where((p) =>
                      (_category == 'All' || p.category == _category) &&
                      p.name.toLowerCase().contains(_query.toLowerCase()))
                  .toList()
                ..sort((a, b) => _lowFirst
                    ? a.price.compareTo(b.price)
                    : b.price.compareTo(a.price));
              return Column(children: [
                Wrap(spacing: 8, children: [
                  for (final c in {'All', ...all.map((p) => p.category)})
                    ChoiceChip(
                      label: Text(c),
                      selected: _category == c,
                      onSelected: (_) => setState(() => _category = c),
                    ),
                ]),
                Expanded(
                  child: ListView.builder(
                    itemCount: list.length,
                    itemBuilder: (context, i) => GestureDetector(
              onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => DetailScreen(product: list[i]))),
              child: ProductCard(
                      product: list[i],
                      onAdd: () => cart.change(list[i], 1),
                    ),
                  ),
                  ),
                ),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}
