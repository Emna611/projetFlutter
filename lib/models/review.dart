import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  final String id;
  final int productId;
  final String userId;
  final int rating;
  final String comment;
  final DateTime createdAt;
  final int helpful;
  final List<String> photos;

  Review({
    required this.id,
    required this.productId,
    required this.userId,
    required this.rating,
    required this.comment,
    required this.createdAt,
    this.helpful = 0,
    this.photos = const [],
  });

  factory Review.fromJson(Map<String, dynamic> json, String id) {
    return Review(
      id: id,
      productId: json['productId'] ?? 0,
      userId: json['userId'] ?? '',
      rating: json['rating'] ?? 0,
      comment: json['comment'] ?? '',
      createdAt: json['createdAt'] is Timestamp
          ? (json['createdAt'] as Timestamp).toDate()
          : DateTime.parse(json['createdAt'] ?? DateTime.now().toIso8601String()),
      helpful: json['helpful'] ?? 0,
      photos: json['photos'] != null ? List<String>.from(json['photos']) : [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'userId': userId,
      'rating': rating,
      'comment': comment,
      'createdAt': Timestamp.fromDate(createdAt),
      'helpful': helpful,
      'photos': photos,
    };
  }
}
