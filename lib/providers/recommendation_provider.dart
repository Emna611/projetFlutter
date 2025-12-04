import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/recommendation_service.dart';

class RecommendationProvider extends ChangeNotifier {
  final RecommendationService _mlService = RecommendationService();

  RecommendationService get service => _mlService;

  // Enregistrer une vue de produit
  void recordProductView(Product product) {
    _mlService.recordView(product);
    notifyListeners();
  }

  // Enregistrer un ajout aux favoris
  void recordFavoriteAdd(Product product) {
    _mlService.recordFavorite(product);
    notifyListeners();
  }

  // Enregistrer un ajout au panier
  void recordCartAdd(Product product) {
    _mlService.recordCart(product);
    notifyListeners();
  }

  // Obtenir les recommandations personnalisées
  List<Product> getPersonalizedRecommendations(List<Product> allProducts) {
    return _mlService.getRecommendations(allProducts);
  }

  // Obtenir les produits similaires
  List<Product> getSimilarProducts(Product product, List<Product> allProducts) {
    return _mlService.getSimilarProducts(product, allProducts);
  }

  // Prédire si l'utilisateur aimera un produit
  bool predictUserPreference(Product product) {
    return _mlService.willUserLike(product);
  }

  // Obtenir le profil ML de l'utilisateur
  Map<String, dynamic> getUserMLProfile() {
    return _mlService.getUserProfile();
  }

  // Réinitialiser le profil
  void resetMLProfile() {
    _mlService.resetProfile();
    notifyListeners();
  }
}
