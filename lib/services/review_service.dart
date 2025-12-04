import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/review.dart';

class ReviewService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Récupère tous les avis pour un produit
  Stream<List<Review>> getProductReviews(int productId) {
    return _firestore
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Review.fromJson(doc.data(), doc.id))
            .toList());
  }

  /// Ajoute un nouvel avis
  Future<void> addReview({
    required int productId,
    required String userId,
    required int rating,
    required String comment,
    List<String> photos = const [],
  }) async {
    await _firestore.collection('reviews').add({
      'productId': productId,
      'userId': userId,
      'rating': rating,
      'comment': comment,
      'createdAt': FieldValue.serverTimestamp(),
      'helpful': 0,
      'photos': photos,
    });
  }

  /// Calcule la note moyenne d'un produit
  Future<Map<String, dynamic>> getProductRating(int productId) async {
    final snapshot = await _firestore
        .collection('reviews')
        .where('productId', isEqualTo: productId)
        .get();

    if (snapshot.docs.isEmpty) {
      return {'averageRating': 0.0, 'totalReviews': 0};
    }

    double totalRating = 0;
    for (var doc in snapshot.docs) {
      totalRating += (doc.data()['rating'] ?? 0);
    }

    return {
      'averageRating': totalRating / snapshot.docs.length,
      'totalReviews': snapshot.docs.length,
    };
  }

  /// Marque un avis comme utile
  Future<void> markHelpful(String reviewId) async {
    await _firestore.collection('reviews').doc(reviewId).update({
      'helpful': FieldValue.increment(1),
    });
  }
}
