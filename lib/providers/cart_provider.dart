import 'package:flutter/material.dart';
import '../models/product.dart';

class CartItem {
  final Product product;
  int quantity;

  CartItem({required this.product, this.quantity = 1});
}

class CartProvider extends ChangeNotifier {
  final Map<int, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();

  int get totalItems => _items.values.fold(0, (v, e) => v + e.quantity);

  double get totalPrice => _items.values.fold(0.0, (v, e) => v + e.product.price * e.quantity);

  void add(Product product) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity++;
    } else {
      _items[product.id] = CartItem(product: product);
    }
    notifyListeners();
  }

  void remove(Product product) {
    if (!_items.containsKey(product.id)) return;
    _items.remove(product.id);
    notifyListeners();
  }

  void changeQuantity(Product product, int quantity) {
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity = quantity;
      if (quantity <= 0) _items.remove(product.id);
      notifyListeners();
    }
  }

  void clear() {
    _items.clear();
    notifyListeners();
  }
}
