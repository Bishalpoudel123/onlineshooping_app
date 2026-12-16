import 'package:flutter/material.dart';
import '../models/cart_store.dart';
import 'confirm_screen.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: const Text('My Cart'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white),
      body: ListenableBuilder(
        listenable: cart,
        builder: (context, _) {
          if (cart.count == 0) {
            return const Center(child: Text('Your cart is empty'));
          }
          return Column(children: [
            Expanded(
              child: ListView(children: [
                for (final e in cart.items.entries)
                  ListTile(
                    title: Text(e.key.name),
                    subtitle: Text('Rs. ${e.key.price.toStringAsFixed(2)}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () => cart.change(e.key, -1)),
                      Text('${e.value}'),
                      IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () => cart.change(e.key, 1)),
                    ]),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ConfirmScreen())),
                child: Text('Checkout  Rs. ${cart.total.toStringAsFixed(2)}'),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
