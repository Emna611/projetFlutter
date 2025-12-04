import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Fetch all categories
  Future<List<String>> fetchCategories() async {
    try {
      final snapshot = await _firestore.collection('categories').get();
      return snapshot.docs.map((doc) => doc['name'] as String).toList();
    } catch (e) {
      print('Error fetching categories: $e');
      return [];
    }
  }

  // Fetch products by category
  Future<List<Product>> fetchProductsByCategory(String category) async {
    try {
      Query query = _firestore.collection('products');
      
      if (category != 'all' && category.isNotEmpty) {
        query = query.where('category', isEqualTo: category);
      }
      
      final snapshot = await query.get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Product(
          id: int.tryParse(doc.id) ?? 0,
          title: data['title'] ?? data['name'] ?? '',
          description: data['description'] ?? '',
          image: data['image'] ?? data['imageUrl'] ?? '',
          price: (data['price'] ?? 0).toDouble(),
          category: data['category'] ?? '',
          rating: Rating(
            rate: (data['rating'] ?? 0).toDouble(),
            count: data['reviews'] ?? 0,
          ),
        );
      }).toList();
    } catch (e) {
      print('Error fetching products: $e');
      return [];
    }
  }

  // Fetch all products
  Future<List<Product>> fetchAllProducts() async {
    return fetchProductsByCategory('all');
  }

  // Fetch new products
  Future<List<Product>> fetchNewProducts({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('isNew', isEqualTo: true)
          .limit(limit)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Product(
          id: int.tryParse(doc.id) ?? 0,
          title: data['title'] ?? data['name'] ?? '',
          description: data['description'] ?? '',
          image: data['image'] ?? data['imageUrl'] ?? '',
          price: (data['price'] ?? 0).toDouble(),
          category: data['category'] ?? '',
          rating: Rating(
            rate: (data['rating'] ?? 0).toDouble(),
            count: data['reviews'] ?? 0,
          ),
        );
      }).toList();
    } catch (e) {
      print('Error fetching new products: $e');
      return [];
    }
  }

  // Fetch sale products
  Future<List<Product>> fetchSaleProducts({int limit = 10}) async {
    try {
      final snapshot = await _firestore
          .collection('products')
          .where('discount', isGreaterThan: 0)
          .limit(limit)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        return Product(
          id: int.tryParse(doc.id) ?? 0,
          title: data['title'] ?? data['name'] ?? '',
          description: data['description'] ?? '',
          image: data['image'] ?? data['imageUrl'] ?? '',
          price: (data['price'] ?? 0).toDouble(),
          category: data['category'] ?? '',
          rating: Rating(
            rate: (data['rating'] ?? 0).toDouble(),
            count: data['reviews'] ?? 0,
          ),
        );
      }).toList();
    } catch (e) {
      print('Error fetching sale products: $e');
      return [];
    }
  }

  // Add a product (for admin)
  Future<void> addProduct(Map<String, dynamic> productData) async {
    try {
      await _firestore.collection('products').add({
        'title': productData['title'] ?? productData['name'] ?? '',
        'description': productData['description'] ?? '',
        'image': productData['image'] ?? productData['imageUrl'] ?? '',
        'price': (productData['price'] ?? 0).toDouble(),
        'category': productData['category'] ?? '',
        'rating': (productData['rating'] ?? 0).toDouble(),
        'reviews': productData['reviews'] ?? 0,
        'isNew': productData['isNew'] ?? false,
        'discount': (productData['discount'] ?? 0).toDouble(),
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding product: $e');
      throw e;
    }
  }

  // Update a product (for admin)
  Future<void> updateProduct(String productId, Map<String, dynamic> productData) async {
    try {
      await _firestore.collection('products').doc(productId).update({
        'title': productData['title'],
        'description': productData['description'],
        'image': productData['image'],
        'price': productData['price'],
        'category': productData['category'],
        'rating': productData['rating'],
        'reviews': productData['reviews'],
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error updating product: $e');
      throw e;
    }
  }

  // Delete a product (for admin)
  Future<void> deleteProduct(String productId) async {
    try {
      await _firestore.collection('products').doc(productId).delete();
    } catch (e) {
      print('Error deleting product: $e');
      throw e;
    }
  }

  // Add a category (for admin)
  Future<void> addCategory(String categoryName) async {
    try {
      await _firestore.collection('categories').add({
        'name': categoryName,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding category: $e');
      throw e;
    }
  }

  // Delete a category (for admin)
  Future<void> deleteCategory(String categoryId) async {
    try {
      await _firestore.collection('categories').doc(categoryId).delete();
    } catch (e) {
      print('Error deleting category: $e');
      throw e;
    }
  }

  // Fetch orders for a user
  Future<List<Map<String, dynamic>>> fetchUserOrders(String userId) async {
    try {
      final snapshot = await _firestore
          .collection('orders')
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error fetching orders: $e');
      return [];
    }
  }

  // Add an order
  Future<String> addOrder(Map<String, dynamic> orderData) async {
    try {
      final docRef = await _firestore.collection('orders').add({
        ...orderData,
        'createdAt': FieldValue.serverTimestamp(),
      });
      return docRef.id;
    } catch (e) {
      print('Error adding order: $e');
      throw e;
    }
  }

  // Fetch reviews for a product
  Future<List<Map<String, dynamic>>> fetchProductReviews(String productId) async {
    try {
      final snapshot = await _firestore
          .collection('reviews')
          .where('productId', isEqualTo: productId)
          .orderBy('createdAt', descending: true)
          .get();
      
      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return data;
      }).toList();
    } catch (e) {
      print('Error fetching reviews: $e');
      return [];
    }
  }

  // Add a review
  Future<void> addReview(Map<String, dynamic> reviewData) async {
    try {
      await _firestore.collection('reviews').add({
        ...reviewData,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Error adding review: $e');
      throw e;
    }
  }

  // Check if collections are empty
  Future<Map<String, bool>> checkCollections() async {
    try {
      final productsSnapshot = await _firestore.collection('products').limit(1).get();
      final categoriesSnapshot = await _firestore.collection('categories').limit(1).get();
      
      return {
        'productsEmpty': productsSnapshot.docs.isEmpty,
        'categoriesEmpty': categoriesSnapshot.docs.isEmpty,
      };
    } catch (e) {
      print('Error checking collections: $e');
      return {
        'productsEmpty': true,
        'categoriesEmpty': true,
      };
    }
  }
}
