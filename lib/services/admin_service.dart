import 'package:cloud_firestore/cloud_firestore.dart';

class AdminService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Récupérer les statistiques
  Future<Map<String, int>> getStats() async {
    try {
      final usersCount = await _firestore.collection('users').get();
      final ordersCount = await _firestore.collection('orders').get();
      final reviewsCount = await _firestore.collection('reviews').get();
      
      return {
        'users': usersCount.docs.length,
        'products': 45, // Vous pouvez ajouter une collection products si nécessaire
        'orders': ordersCount.docs.length,
        'reviews': reviewsCount.docs.length,
      };
    } catch (e) {
      print('Erreur lors de la récupération des stats: $e');
      return {'users': 0, 'products': 0, 'orders': 0, 'reviews': 0};
    }
  }

  // Récupérer les activités récentes
  Stream<List<ActivityItem>> getRecentActivities() {
    return _firestore
        .collection('activities')
        .orderBy('timestamp', descending: true)
        .limit(10)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => ActivityItem.fromFirestore(doc))
            .toList());
  }

  // Ajouter une activité (appelé lors d'actions importantes)
  Future<void> addActivity({
    required String type,
    required String title,
    required String subtitle,
  }) async {
    try {
      await _firestore.collection('activities').add({
        'type': type,
        'title': title,
        'subtitle': subtitle,
        'timestamp': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de l\'ajout de l\'activité: $e');
    }
  }
}

class ActivityItem {
  final String type;
  final String title;
  final String subtitle;
  final DateTime timestamp;

  ActivityItem({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.timestamp,
  });

  factory ActivityItem.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ActivityItem(
      type: data['type'] ?? 'unknown',
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  String getTimeAgo() {
    final difference = DateTime.now().difference(timestamp);
    
    if (difference.inMinutes < 1) {
      return 'À l\'instant';
    } else if (difference.inMinutes < 60) {
      return 'Il y a ${difference.inMinutes} min';
    } else if (difference.inHours < 24) {
      return 'Il y a ${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return 'Il y a ${difference.inDays}j';
    } else {
      return 'Il y a ${(difference.inDays / 7).floor()} sem';
    }
  }
}
