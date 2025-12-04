// Script pour importer manuellement les produits dans Firestore
// Exécutez: flutter run lib/scripts/import_products.dart

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import '../firebase_options.dart';
import '../services/api_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  print('🚀 Démarrage de l\'importation des produits...');
  
  try {
    final apiService = ApiService();
    await apiService.importProductsFromAPI();
    print('✅ Importation terminée avec succès!');
    print('📊 Vérifiez Firebase Console: https://console.firebase.google.com/project/shoply-app-52880/firestore');
  } catch (e) {
    print('❌ Erreur lors de l\'importation: $e');
  }
}
