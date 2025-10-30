// lib/providers/cart_provider.dart
import 'package:flutter/foundation.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int qty;
  String? color;
  CartItem({required this.product, this.qty = 1, this.color});
}

class CartProvider extends ChangeNotifier {
  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);
  int get itemCount => _items.length;
  double get total => _items.fold(0.0, (sum, it) => sum + it.product.price * it.qty);

  void add(Product product, {int qty = 1, String? color}) {
    final exist = _items.indexWhere((c) => c.product.id == product.id && (c.color ?? '') == (color ?? ''));
    if (exist >= 0) {
      _items[exist].qty += qty;
    } else {
      _items.add(CartItem(product: product, qty: qty, color: color));
    }
    notifyListeners();
  }

  void changeQty(CartItem it, int newQty) {
    if (newQty <= 0) {
      _items.remove(it);
    } else {
      it.qty = newQty;
    }
    notifyListeners();
  }

  void remove(CartItem it) {
    _items.remove(it);
    notifyListeners();
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
