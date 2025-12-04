import 'dart:math';
import '../models/product.dart';

/// Service de recommandation de produits basé sur ML/IA
/// Utilise un algorithme de filtrage collaboratif et analyse comportementale
class RecommendationService {
  // Historique des interactions utilisateur (simule le profil ML)
  final List<int> _viewedProducts = [];
  final List<int> _favoriteProducts = [];
  final List<int> _cartProducts = [];
  final Map<String, double> _categoryPreferences = {};

  /// Enregistrer qu'un produit a été vu
  void recordView(Product product) {
    _viewedProducts.add(product.id);
    _updateCategoryPreference(product.category, 0.1);
  }

  /// Enregistrer qu'un produit a été ajouté aux favoris
  void recordFavorite(Product product) {
    _favoriteProducts.add(product.id);
    _updateCategoryPreference(product.category, 0.3);
  }

  /// Enregistrer qu'un produit a été ajouté au panier
  void recordCart(Product product) {
    _cartProducts.add(product.id);
    _updateCategoryPreference(product.category, 0.5);
  }

  /// Mettre à jour les préférences de catégorie (Learning)
  void _updateCategoryPreference(String category, double weight) {
    _categoryPreferences[category] = 
        (_categoryPreferences[category] ?? 0.0) + weight;
  }

  /// Algorithme ML : Calcul du score de similarité entre produits
  double _calculateSimilarity(Product p1, Product p2) {
    double score = 0.0;

    // 1. Similarité de catégorie (40%)
    if (p1.category == p2.category) {
      score += 0.4;
    }

    // 2. Similarité de prix (30%)
    double priceDiff = (p1.price - p2.price).abs();
    double priceMax = max(p1.price, p2.price);
    if (priceMax > 0) {
      score += 0.3 * (1 - min(priceDiff / priceMax, 1.0));
    }

    // 3. Similarité de rating (30%)
    double ratingDiff = (p1.rating.rate - p2.rating.rate).abs();
    score += 0.3 * (1 - ratingDiff / 5.0);

    return score;
  }

  /// Calculer le score de recommandation pour un produit (IA)
  double _calculateRecommendationScore(Product product) {
    double score = 0.0;

    // 1. Score basé sur les préférences de catégorie apprises (40%)
    double categoryScore = _categoryPreferences[product.category] ?? 0.0;
    score += categoryScore * 0.4;

    // 2. Score basé sur les produits similaires vus (30%)
    double viewSimilarity = 0.0;
    for (int viewedId in _viewedProducts.take(10)) {
      // On simule la récupération du produit vu
      viewSimilarity += 0.1; // Simplifié pour démo
    }
    score += min(viewSimilarity, 1.0) * 0.3;

    // 3. Score basé sur la popularité (rating * count) (20%)
    double popularityScore = (product.rating.rate / 5.0) * 
                            min(product.rating.count / 100.0, 1.0);
    score += popularityScore * 0.2;

    // 4. Bonus pour les produits non vus (découverte) (10%)
    if (!_viewedProducts.contains(product.id)) {
      score += 0.1;
    }

    return score;
  }

  /// Obtenir les recommandations personnalisées (Algorithme principal)
  List<Product> getRecommendations(List<Product> allProducts, {int limit = 10}) {
    // Si pas d'historique, recommander les plus populaires
    if (_viewedProducts.isEmpty && 
        _favoriteProducts.isEmpty && 
        _cartProducts.isEmpty) {
      return _getPopularProducts(allProducts, limit);
    }

    // Calculer le score ML pour chaque produit
    List<MapEntry<Product, double>> scoredProducts = [];
    
    for (var product in allProducts) {
      // Ne pas recommander les produits déjà en favoris ou panier
      if (_favoriteProducts.contains(product.id) || 
          _cartProducts.contains(product.id)) {
        continue;
      }

      double score = _calculateRecommendationScore(product);
      scoredProducts.add(MapEntry(product, score));
    }

    // Trier par score décroissant (ML sorting)
    scoredProducts.sort((a, b) => b.value.compareTo(a.value));

    // Retourner les top N recommandations
    return scoredProducts
        .take(limit)
        .map((entry) => entry.key)
        .toList();
  }

  /// Recommandations basées sur un produit spécifique (Similarité)
  List<Product> getSimilarProducts(
    Product baseProduct, 
    List<Product> allProducts, 
    {int limit = 6}
  ) {
    List<MapEntry<Product, double>> similarProducts = [];

    for (var product in allProducts) {
      // Ne pas inclure le produit lui-même
      if (product.id == baseProduct.id) continue;

      double similarity = _calculateSimilarity(baseProduct, product);
      similarProducts.add(MapEntry(product, similarity));
    }

    // Trier par similarité décroissante
    similarProducts.sort((a, b) => b.value.compareTo(a.value));

    return similarProducts
        .take(limit)
        .map((entry) => entry.key)
        .toList();
  }

  /// Prédire si l'utilisateur aimera un produit (Classification ML)
  bool willUserLike(Product product) {
    double score = _calculateRecommendationScore(product);
    
    // Seuil de classification : score > 0.5 = probable
    return score > 0.5;
  }

  /// Obtenir les catégories préférées de l'utilisateur (Analyse comportementale)
  List<String> getPreferredCategories() {
    var sorted = _categoryPreferences.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    
    return sorted.take(3).map((e) => e.key).toList();
  }

  /// Obtenir les statistiques ML du profil utilisateur
  Map<String, dynamic> getUserProfile() {
    return {
      'totalViews': _viewedProducts.length,
      'totalFavorites': _favoriteProducts.length,
      'totalCart': _cartProducts.length,
      'categoryPreferences': _categoryPreferences,
      'preferredCategories': getPreferredCategories(),
      'profileMaturity': min(
        (_viewedProducts.length + 
         _favoriteProducts.length * 2 + 
         _cartProducts.length * 3) / 20.0, 
        1.0
      ),
    };
  }

  /// Produits populaires par défaut (Cold start problem solution)
  List<Product> _getPopularProducts(List<Product> allProducts, int limit) {
    var sorted = List<Product>.from(allProducts);
    sorted.sort((a, b) {
      double scoreA = a.rating.rate * log(a.rating.count + 1);
      double scoreB = b.rating.rate * log(b.rating.count + 1);
      return scoreB.compareTo(scoreA);
    });
    return sorted.take(limit).toList();
  }

  /// Réinitialiser le profil ML
  void resetProfile() {
    _viewedProducts.clear();
    _favoriteProducts.clear();
    _cartProducts.clear();
    _categoryPreferences.clear();
  }
}
