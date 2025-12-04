import 'package:cloud_firestore/cloud_firestore.dart';

class CategoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Récupérer toutes les catégories
  Stream<List<Category>> getCategories() {
    return _firestore
        .collection('categories')
        .orderBy('order', descending: false)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => Category.fromFirestore(doc))
            .toList());
  }

  // Récupérer une catégorie par son ID
  Future<Category?> getCategoryById(String id) async {
    try {
      final doc = await _firestore.collection('categories').doc(id).get();
      if (doc.exists) {
        return Category.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération de la catégorie: $e');
      return null;
    }
  }

  // Ajouter une nouvelle catégorie (admin uniquement)
  Future<void> addCategory(Category category) async {
    try {
      await _firestore.collection('categories').add({
        'name': category.name,
        'nameEn': category.nameEn,
        'icon': category.icon,
        'color': category.color,
        'order': category.order,
        'isActive': category.isActive,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de l\'ajout de la catégorie: $e');
      rethrow;
    }
  }

  // Mettre à jour une catégorie (admin uniquement)
  Future<void> updateCategory(String id, Category category) async {
    try {
      await _firestore.collection('categories').doc(id).update({
        'name': category.name,
        'nameEn': category.nameEn,
        'icon': category.icon,
        'color': category.color,
        'order': category.order,
        'isActive': category.isActive,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      print('Erreur lors de la mise à jour de la catégorie: $e');
      rethrow;
    }
  }

  // Supprimer une catégorie (admin uniquement)
  Future<void> deleteCategory(String id) async {
    try {
      await _firestore.collection('categories').doc(id).delete();
    } catch (e) {
      print('Erreur lors de la suppression de la catégorie: $e');
      rethrow;
    }
  }

  // Initialiser les catégories par défaut (à appeler une seule fois)
  Future<void> initializeDefaultCategories() async {
    try {
      final existingCategories = await _firestore.collection('categories').limit(1).get();
      
      // Si des catégories existent déjà, ne rien faire
      if (existingCategories.docs.isNotEmpty) {
        print('Les catégories existent déjà.');
        return;
      }

      // Créer les catégories par défaut
      final defaultCategories = [
        {
          'name': 'Femmes',
          'nameEn': 'Women',
          'icon': 'woman',
          'color': 0xFFE91E63,
          'order': 1,
          'isActive': true,
        },
        {
          'name': 'Hommes',
          'nameEn': 'Men',
          'icon': 'man',
          'color': 0xFF2196F3,
          'order': 2,
          'isActive': true,
        },
        {
          'name': 'Électronique',
          'nameEn': 'Electronics',
          'icon': 'devices',
          'color': 0xFF9C27B0,
          'order': 3,
          'isActive': true,
        },
        {
          'name': 'Bijoux',
          'nameEn': 'Jewelry',
          'icon': 'diamond',
          'color': 0xFFFFD700,
          'order': 4,
          'isActive': true,
        },
      ];

      for (var categoryData in defaultCategories) {
        await _firestore.collection('categories').add({
          ...categoryData,
          'createdAt': FieldValue.serverTimestamp(),
        });
      }

      print('✅ Catégories par défaut créées avec succès!');
    } catch (e) {
      print('Erreur lors de l\'initialisation des catégories: $e');
    }
  }
}

class Category {
  final String? id;
  final String name;
  final String nameEn;
  final String icon;
  final int color;
  final int order;
  final bool isActive;
  final DateTime? createdAt;

  Category({
    this.id,
    required this.name,
    required this.nameEn,
    required this.icon,
    required this.color,
    required this.order,
    this.isActive = true,
    this.createdAt,
  });

  factory Category.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Category(
      id: doc.id,
      name: data['name'] ?? '',
      nameEn: data['nameEn'] ?? '',
      icon: data['icon'] ?? 'category',
      color: data['color'] ?? 0xFF9E9E9E,
      order: data['order'] ?? 0,
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'name': name,
      'nameEn': nameEn,
      'icon': icon,
      'color': color,
      'order': order,
      'isActive': isActive,
    };
  }
}
