import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class ApiService {
  static const base = 'https://fakestoreapi.com';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<List<Product>> fetchProducts() async {
    final url = Uri.parse('$base/products');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final List<dynamic> data = json.decode(res.body);
      return data.map((e) => Product.fromJson(e)).toList();
    }
    throw Exception('Failed to load products');
  }

  Future<List<String>> fetchCategories() async {
    final url = Uri.parse('$base/products/categories');
    final res = await http.get(url);
    if (res.statusCode == 200) {
      final List<dynamic> data = json.decode(res.body);
      return data.map((e) => e.toString()).toList();
    }
    throw Exception('Failed to load categories');
  }

  // Import products from API to Firestore
  Future<void> importProductsFromAPI() async {
    try {
      print('📥 Fetching products from API...');
      final products = await fetchProducts();
      print('✅ Fetched ${products.length} products');
      
      print('📤 Importing to Firestore...');
      final batch = _firestore.batch();
      
      for (var product in products) {
        final docRef = _firestore.collection('products').doc();
        batch.set(docRef, {
          'title': product.title,
          'description': product.description,
          'image': product.image,
          'price': product.price,
          'category': product.category,
          'rating': product.rating.rate,
          'reviews': product.rating.count,
          'isNew': product.id <= 5, // First 5 products marked as new
          'discount': product.id % 3 == 0 ? 20.0 : 0.0, // Every 3rd product has 20% discount
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      
      await batch.commit();
      print('✅ Successfully imported ${products.length} products to Firestore');
      
      // Also import categories
      print('📥 Fetching categories from API...');
      final categories = await fetchCategories();
      print('✅ Fetched ${categories.length} categories');
      
      print('📤 Importing categories to Firestore...');
      final catBatch = _firestore.batch();
      
      for (var category in categories) {
        final docRef = _firestore.collection('categories').doc();
        catBatch.set(docRef, {
          'name': category,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }
      
      await catBatch.commit();
      print('✅ Successfully imported ${categories.length} categories to Firestore');
      
    } catch (e) {
      print('❌ Error importing products: $e');
      rethrow;
    }
  }
}
