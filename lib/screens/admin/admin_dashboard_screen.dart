import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../../services/admin_service.dart';
import 'admin_users_screen.dart';
import 'admin_products_screen.dart';
import 'admin_reviews_screen.dart';
import 'admin_categories_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  static const routeName = '/admin';
  const AdminDashboardScreen({Key? key}) : super(key: key);

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const AdminOverviewScreen(),
    const AdminUsersScreen(),
    const AdminProductsScreen(),
    const AdminCategoriesScreen(),
    const AdminReviewsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    
    // Vérification de sécurité - Rediriger si non admin
    if (!auth.isAdmin) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacementNamed('/');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Accès refusé. Vous n\'êtes pas administrateur.'), backgroundColor: Colors.red),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: Row(
        children: [
          // Sidebar
          Container(
            width: 250,
            color: const Color(0xFF2D3436),
            child: Column(
              children: [
                const SizedBox(height: 40),
                // Logo
                Container(
                  padding: const EdgeInsets.all(20),
                  child: Row(
                    children: const [
                      Icon(Icons.admin_panel_settings, color: Colors.white, size: 32),
                      SizedBox(width: 12),
                      Text('Admin Panel', style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                const Divider(color: Colors.white24),
                const SizedBox(height: 20),
                // Menu Items
                _buildMenuItem(0, Icons.dashboard, 'Dashboard'),
                _buildMenuItem(1, Icons.people, 'Utilisateurs'),
                _buildMenuItem(2, Icons.inventory, 'Produits'),
                _buildMenuItem(3, Icons.category, 'Catégories'),
                _buildMenuItem(4, Icons.comment, 'Avis'),
                const Spacer(),
                const Divider(color: Colors.white24),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.white70),
                  title: const Text('Déconnexion', style: TextStyle(color: Colors.white70)),
                  onTap: () {
                    Provider.of<AuthProvider>(context, listen: false).signOut();
                    Navigator.of(context).pushReplacementNamed('/');
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.home, color: Colors.white70),
                  title: const Text('Retour au site', style: TextStyle(color: Colors.white70)),
                  onTap: () => Navigator.of(context).pushReplacementNamed('/'),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
          // Main Content
          Expanded(
            child: _screens[_selectedIndex],
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(int index, IconData icon, String title) {
    final isSelected = _selectedIndex == index;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFDB3022) : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListTile(
        leading: Icon(icon, color: isSelected ? Colors.white : Colors.white70),
        title: Text(title, style: TextStyle(color: isSelected ? Colors.white : Colors.white70, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        onTap: () => setState(() => _selectedIndex = index),
      ),
    );
  }
}

class AdminOverviewScreen extends StatefulWidget {
  const AdminOverviewScreen({Key? key}) : super(key: key);

  @override
  State<AdminOverviewScreen> createState() => _AdminOverviewScreenState();
}

class _AdminOverviewScreenState extends State<AdminOverviewScreen> {
  final AdminService _adminService = AdminService();
  Map<String, int>? _stats;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  Future<void> _loadStats() async {
    final stats = await _adminService.getStats();
    setState(() => _stats = stats);
  }

  Future<void> _addSampleActivities() async {
    // Ajouter des activités d'exemple
    await _adminService.addActivity(
      type: 'user',
      title: 'Nouvel utilisateur inscrit',
      subtitle: 'marie.dupont@email.com',
    );
    
    await _adminService.addActivity(
      type: 'order',
      title: 'Nouvelle commande',
      subtitle: 'Commande #${DateTime.now().millisecondsSinceEpoch % 10000} - 150 DT',
    );
    
    await _adminService.addActivity(
      type: 'review',
      title: 'Nouvel avis',
      subtitle: 'Produit: Montre Élégante - 5 étoiles',
    );
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('✅ Activités de test ajoutées!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Dashboard', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  ElevatedButton.icon(
                    onPressed: _addSampleActivities,
                    icon: const Icon(Icons.add),
                    label: const Text('Ajouter activités test'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.purple,
                      foregroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _loadStats,
                    tooltip: 'Actualiser',
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Stats Cards avec données dynamiques
          if (_stats == null)
            const Center(child: CircularProgressIndicator())
          else
            Row(
              children: [
                _buildStatCard('Utilisateurs', '${_stats!['users']}', Icons.people, Colors.blue),
                const SizedBox(width: 16),
                _buildStatCard('Produits', '${_stats!['products']}', Icons.inventory, Colors.green),
                const SizedBox(width: 16),
                _buildStatCard('Commandes', '${_stats!['orders']}', Icons.shopping_cart, Colors.orange),
                const SizedBox(width: 16),
                _buildStatCard('Avis', '${_stats!['reviews']}', Icons.comment, Colors.purple),
              ],
            ),
          const SizedBox(height: 32),
          // Recent Activity avec données dynamiques
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Activité Récente', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  Expanded(
                    child: StreamBuilder<List<ActivityItem>>(
                      stream: _adminService.getRecentActivities(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.waiting) {
                          return const Center(child: CircularProgressIndicator());
                        }
                        
                        if (snapshot.hasError) {
                          return Center(child: Text('Erreur: ${snapshot.error}'));
                        }

                        final activities = snapshot.data ?? [];
                        
                        if (activities.isEmpty) {
                          return Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.history, size: 64, color: Colors.grey[300]),
                                const SizedBox(height: 16),
                                Text(
                                  'Aucune activité récente',
                                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                                ),
                              ],
                            ),
                          );
                        }

                        return ListView.builder(
                          itemCount: activities.length,
                          itemBuilder: (context, index) {
                            final activity = activities[index];
                            return _buildActivityItem(activity);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                Text(title, style: TextStyle(color: Colors.grey[600])),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityItem(ActivityItem activity) {
    IconData icon;
    Color color;

    switch (activity.type) {
      case 'user':
        icon = Icons.person_add;
        color = Colors.green;
        break;
      case 'order':
        icon = Icons.shopping_bag;
        color = Colors.blue;
        break;
      case 'review':
        icon = Icons.star;
        color = Colors.amber;
        break;
      case 'product':
        icon = Icons.add_box;
        color = Colors.purple;
        break;
      default:
        icon = Icons.info;
        color = Colors.grey;
    }

    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(activity.title),
      subtitle: Text(activity.subtitle),
      trailing: Text(
        activity.getTimeAgo(),
        style: TextStyle(color: Colors.grey[500], fontSize: 12),
      ),
    );
  }
}
