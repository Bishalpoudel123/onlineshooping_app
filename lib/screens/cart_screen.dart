import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart_cubit.dart';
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
      // ListenableBuilder(listenable: cart, ...) ko sattama BlocBuilder
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, cartState) {
          if (cartState.count == 0) {
            return const Center(child: Text('Your cart is empty'));
          }
          return Column(children: [
            Expanded(
              child: ListView(children: [
                for (final e in cartState.items.entries)
                  ListTile(
                    title: Text(e.key.name),
                    subtitle: Text('Rs. ${e.key.price.toStringAsFixed(2)}'),
                    trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                      IconButton(
                          icon: const Icon(Icons.remove),
                          // cart.change(...) ko sattama
                          // context.read<CartCubit>().change(...)
                          onPressed: () =>
                              context.read<CartCubit>().change(e.key, -1)),
                      Text('${e.value}'),
                      IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () =>
                              context.read<CartCubit>().change(e.key, 1)),
                    ]),
                  ),
              ]),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const ConfirmScreen())),
                child:
                    Text('Checkout  Rs. ${cartState.total.toStringAsFixed(2)}'),
              ),
            ),
          ]);
        },
      ),
    );
  }
}
