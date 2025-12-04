import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/api_service.dart';
import '../providers/auth_provider.dart';
import '../screens/login_screen.dart';
import '../screens/register_screen.dart';
import '../screens/orders_screen.dart';
import '../screens/admin/admin_dashboard_screen.dart';

class AppDrawer extends StatelessWidget {
  const AppDrawer({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final isAdmin = auth.isAdmin;
    
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(color: Color(0xFFDB3022)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: const [
                  Icon(Icons.store, size: 48, color: Colors.white),
                  SizedBox(width: 12),
                  Text('Shoply', style: TextStyle(fontSize: 24, color: Colors.white, fontWeight: FontWeight.bold))
                ]),
                const Spacer(),
                if (auth.user != null) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(auth.user!.displayName ?? 'Utilisateur', style: const TextStyle(color: Colors.white, fontSize: 16)),
                            Text(auth.user!.email ?? '', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                          ],
                        ),
                      ),
                      if (isAdmin)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                          child: const Text('ADMIN', style: TextStyle(color: Color(0xFFDB3022), fontSize: 10, fontWeight: FontWeight.bold)),
                        ),
                    ],
                  ),
                ] else
                  const Text('Non connecté', style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
          ListTile(
            leading: const Icon(Icons.home),
            title: const Text('Accueil'),
            onTap: () => Navigator.of(context).pushReplacementNamed('/'),
          ),
          ExpansionTile(
            leading: const Icon(Icons.category),
            title: const Text('Catégories'),
            children: [
              FutureBuilder<List<String>>(
                future: ApiService().fetchCategories(),
                builder: (c, s) {
                  if (s.connectionState == ConnectionState.waiting) return const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator());
                  if (s.hasError) return ListTile(title: Text('Erreur: ${s.error}'));
                  final cats = s.data ?? [];
                  return Column(
                    children: cats.map((cat) => ListTile(
                      title: Text(cat.toUpperCase()),
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.of(context).pushNamed('/category', arguments: cat);
                      },
                    )).toList(),
                  );
                },
              )
            ],
          ),
          const Divider(),
          if (auth.user != null) ...[
             ListTile(
               leading: const Icon(Icons.payment),
               title: const Text('Mes Commandes'),
               onTap: () => Navigator.of(context).pushNamed(OrdersScreen.routeName),
             ),
             // Admin Panel - SEULEMENT visible pour le compte admin
             if (isAdmin) ...[
               const Divider(),
               ListTile(
                 leading: const Icon(Icons.admin_panel_settings, color: Color(0xFFDB3022)),
                 title: const Text('Panel Admin', style: TextStyle(color: Color(0xFFDB3022), fontWeight: FontWeight.bold)),
                 onTap: () => Navigator.of(context).pushNamed(AdminDashboardScreen.routeName),
               ),
             ],
             const Divider(),
             ListTile(
               leading: const Icon(Icons.exit_to_app),
               title: const Text('Se déconnecter'),
               onTap: () {
                 auth.signOut();
                 Navigator.of(context).pop();
               },
             ),
          ] else ...[
             ListTile(
               leading: const Icon(Icons.login),
               title: const Text('Se connecter'),
               onTap: () => Navigator.of(context).pushNamed(LoginScreen.routeName),
             ),
             ListTile(
               leading: const Icon(Icons.person_add),
               title: const Text('S\'inscrire'),
               onTap: () => Navigator.of(context).pushNamed(RegisterScreen.routeName),
             ),
          ],
          const Divider(),
          ListTile(
            leading: const Icon(Icons.settings),
            title: const Text('Paramètres'),
            onTap: () => Navigator.of(context).pushNamed('/settings'),
          ),
        ],
      ),
    );
  }
}
