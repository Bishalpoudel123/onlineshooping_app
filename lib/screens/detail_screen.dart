import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart_cubit.dart';
import '../models/product.dart';
import '../servies/fav_servies.dart';

class DetailScreen extends StatelessWidget {
  final ProductCart product;
  const DetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(product.name), actions: [
        StreamBuilder<Set<String>>(
          stream: FavService.watch(),
          builder: (_, snap) {
            final fav = snap.data?.contains(product.name) ?? false;
            return IconButton(
              icon: Icon(fav ? Icons.favorite : Icons.favorite_border,
                  color: Colors.red),
              onPressed: () => FavService.toggle(product.name, fav),
            );
          },
        ),
      ]),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Image.network(product.image,
            height: 280,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.broken_image, size: 120)),
        const SizedBox(height: 16),
        Text('Rs. ${product.price.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 26, color: Colors.green)),
        const SizedBox(height: 8),
        Text(product.description),
        const SizedBox(height: 24),
        FilledButton.icon(
          icon: const Icon(Icons.add_shopping_cart),
          label: const Text('Add to cart'),
          onPressed: () {
            context.read<CartCubit>().change(product, 1);
            ScaffoldMessenger.of(context)
                .showSnackBar(const SnackBar(content: Text('Added to cart')));
          },
        ),
      ]),
    );
  }
}
