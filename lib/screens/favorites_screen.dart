import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import '../models/product.dart';
import '../servies/fav_servies.dart';
import 'detail_screen.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Favorites')),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection('products').snapshots(),
        builder: (_, products) => StreamBuilder<Set<String>>(
          stream: FavService.watch(),
          builder: (_, snap) {
          final list = (products.data?.docs ?? [])
              .map((d) => ProductCart.fromMap(d.id, d.data()))
              .where((p) => snap.data?.contains(p.name) ?? false)
              .toList();
          if (list.isEmpty) {
            return const Center(child: Text('No favorites yet'));
          }
          return ListView(children: [
            for (final p in list)
              ListTile(
                title: Text(p.name),
                subtitle: Text('Rs. ${p.price.toStringAsFixed(2)}'),
                trailing: IconButton(
                    icon: const Icon(Icons.favorite, color: Colors.red),
                    onPressed: () => FavService.toggle(p.name, true)),
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => DetailScreen(product: p))),
              ),
          ]);
          },
        ),
      ),
    );
  }
}
