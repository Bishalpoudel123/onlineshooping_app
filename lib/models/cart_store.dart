import 'package:flutter/foundation.dart';
import 'product.dart';

class CartStore extends ChangeNotifier {
  final Map<ProductCart, int> _items = {};
  Map<ProductCart, int> get items => Map.unmodifiable(_items);
  int get count => _items.values.fold(0, (a, b) => a + b);
  double get total =>
      _items.entries.fold(0.0, (s, e) => s + e.key.price * e.value);

  void change(ProductCart p, int by) {
    final q = (_items[p] ?? 0) + by;
    q <= 0 ? _items.remove(p) : _items[p] = q;
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}

final cart = CartStore();
