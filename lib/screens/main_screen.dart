import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../models/cart_cubit.dart';
import 'block_gate.dart';
import 'cart_screen.dart';
import 'favorites_screen.dart';
import 'homepage_screen.dart';
import 'profile.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return BlockGate(
        child: Scaffold(
      body: IndexedStack(index: _index, children: const [
        HomepageScreen(),
        CartScreen(),
        FavoritesScreen(),
        Profile(),
      ]),
      // ListenableBuilder(listenable: cart, ...) ko sattama
      // BlocBuilder<CartCubit, CartState> — jaba pani CartCubit ma
      // emit(naya state) huncha, yo tala ko builder auto-rebuild huncha.
      bottomNavigationBar: BlocBuilder<CartCubit, CartState>(
        builder: (_, cartState) => BottomNavigationBar(
          currentIndex: _index,
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.red,
          onTap: (i) => setState(() => _index = i),
          items: [
            const BottomNavigationBarItem(
                icon: Icon(Icons.home), label: 'Home'),
            BottomNavigationBarItem(
              icon: Badge(
                isLabelVisible: cartState.count > 0,
                label: Text('${cartState.count}'),
                child: const Icon(Icons.shopping_cart),
              ),
              label: 'Cart',
            ),
            const BottomNavigationBarItem(
                icon: Icon(Icons.favorite), label: 'Favorites'),
            const BottomNavigationBarItem(
                icon: Icon(Icons.person), label: 'Profile'),
          ],
        ),
      ),
    ));
  }
}
