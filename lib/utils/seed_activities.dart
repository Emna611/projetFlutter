import '../services/admin_service.dart';

/// Script pour ajouter des activités de test au dashboard admin
/// Appelez cette fonction une fois pour remplir la base de données
Future<void> seedActivities() async {
  final adminService = AdminService();
  
  // Ajouter des activités d'exemple
  await adminService.addActivity(
    type: 'user',
    title: 'Nouvel utilisateur inscrit',
    subtitle: 'marie.dupont@email.com',
  );
  
  await adminService.addActivity(
    type: 'order',
    title: 'Nouvelle commande',
    subtitle: 'Commande #1234 - 150 DT',
  );
  
  await adminService.addActivity(
    type: 'review',
    title: 'Nouvel avis',
    subtitle: 'Produit: Montre Élégante - 5 étoiles',
  );
  
  await adminService.addActivity(
    type: 'product',
    title: 'Produit ajouté',
    subtitle: 'Jean Slim - 49.99 DT',
  );
  
  await adminService.addActivity(
    type: 'order',
    title: 'Commande expédiée',
    subtitle: 'Commande #1235 vers Tunis',
  );
  
  await adminService.addActivity(
    type: 'user',
    title: 'Nouvel utilisateur inscrit',
    subtitle: 'ahmed.ben@email.com',
  );
  
  await adminService.addActivity(
    type: 'review',
    title: 'Nouvel avis',
    subtitle: 'Produit: T-shirt Blanc - 4 étoiles',
  );
  
  print('✅ Activités de test ajoutées avec succès!');
}
