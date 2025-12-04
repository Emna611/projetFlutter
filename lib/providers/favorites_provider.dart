import 'package:flutter/material.dart';
import '../models/product.dart';

class FavoritesProvider with ChangeNotifier {
  final List<Map<String, dynamic>> _favorites = [];

  List<Map<String, dynamic>> get favorites => _favorites;

  bool isFavorite(dynamic productId, String size) {
    return _favorites.any((item) => 
      item['product'].id.toString() == productId.toString() && item['size'] == size
    );
  }

  void addFavorite(Product product, String size) {
    if (!isFavorite(product.id, size)) {
      _favorites.add({
        'product': product,
        'size': size,
      });
      notifyListeners();
    }
  }

  void removeFavorite(dynamic productId, String size) {
    _favorites.removeWhere((item) => 
      item['product'].id.toString() == productId.toString() && item['size'] == size
    );
    notifyListeners();
  }

  void toggleFavorite(Product product, String size) {
    if (isFavorite(product.id, size)) {
      removeFavorite(product.id, size);
    } else {
      addFavorite(product, size);
    }
  }
}
