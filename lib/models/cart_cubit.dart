// lib/models/cart_cubit.dart
//
// BLoC pattern (Cubit) version of cart_store.dart.
// Cubit euta simplified BLoC ho — events class alag nabanaera,
// direct function call garera state emit garincha.

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'product.dart';

/// Cart ko state — immutable (change garda naya object banincha, purano
/// object modify hudaina). Equatable le '==' comparison auto-generate garcha,
/// taki BlocBuilder le unnecessary rebuild na garos.
class CartState extends Equatable {
  final Map<ProductCart, int> items;

  const CartState(this.items);

  int get count => items.values.fold(0, (a, b) => a + b);
  double get total =>
      items.entries.fold(0.0, (s, e) => s + e.key.price * e.value);

  static const empty = CartState({});

  @override
  List<Object?> get props => [items];
}

/// CartCubit — business logic euta yehi class ma hunchha.
/// ChangeNotifier ko 'notifyListeners()' ko sattama, yaha 'emit(naya state)'
/// use garincha — Cubit le aafai sabai listener (BlocBuilder) lai rebuild
/// garauncha.
class CartCubit extends Cubit<CartState> {
  CartCubit() : super(CartState.empty);

  void change(ProductCart p, int by) {
    final items = Map<ProductCart, int>.from(state.items);
    final q = (items[p] ?? 0) + by;
    q <= 0 ? items.remove(p) : items[p] = q;
    emit(CartState(items)); // naya state emit garne — ChangeNotifier ko
    // notifyListeners() jasto, tara immutable tarika le
  }

  void clear() => emit(CartState.empty);
}
