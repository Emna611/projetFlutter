import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminUsersScreen extends StatefulWidget {
  const AdminUsersScreen({Key? key}) : super(key: key);

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _searchQuery = '';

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
              const Text('Gestion des Utilisateurs', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              SizedBox(
                width: 300,
                child: TextField(
                  onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                  decoration: InputDecoration(
                    hintText: 'Rechercher un utilisateur...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
              ),
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('users').snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Erreur: ${snapshot.error}'));
                  }
                  
                  final users = snapshot.data?.docs ?? [];
                  final filteredUsers = users.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final email = (data['email'] ?? '').toString().toLowerCase();
                    final name = (data['name'] ?? '').toString().toLowerCase();
                    return email.contains(_searchQuery) || name.contains(_searchQuery);
                  }).toList();

                  if (filteredUsers.isEmpty) {
                    return const Center(child: Text('Aucun utilisateur trouvé'));
                  }

                  return SingleChildScrollView(
                    child: DataTable(
                      columnSpacing: 20,
                      columns: const [
                        DataColumn(label: Text('Email', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Nom', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Date inscription', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Statut', style: TextStyle(fontWeight: FontWeight.bold))),
                        DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
                      ],
                      rows: filteredUsers.map((doc) {
                        final data = doc.data() as Map<String, dynamic>;
                        final isBlocked = data['isBlocked'] ?? false;
                        return DataRow(cells: [
                          DataCell(Text(data['email'] ?? 'N/A')),
                          DataCell(Text(data['name'] ?? 'N/A')),
                          DataCell(Text(_formatDate(data['createdAt']))),
                          DataCell(
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: isBlocked ? Colors.red.withOpacity(0.1) : Colors.green.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                isBlocked ? 'Bloqué' : 'Actif',
                                style: TextStyle(color: isBlocked ? Colors.red : Colors.green, fontSize: 12),
                              ),
                            ),
                          ),
                          DataCell(Row(
                            children: [
                              IconButton(
                                icon: Icon(isBlocked ? Icons.lock_open : Icons.lock, color: isBlocked ? Colors.green : Colors.orange),
                                tooltip: isBlocked ? 'Débloquer' : 'Bloquer',
                                onPressed: () => _toggleBlockUser(doc.id, isBlocked),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                tooltip: 'Supprimer',
                                onPressed: () => _confirmDeleteUser(doc.id, data['email']),
                              ),
                            ],
                          )),
                        ]);
                      }).toList(),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return 'N/A';
    if (date is Timestamp) {
      final d = date.toDate();
      return '${d.day}/${d.month}/${d.year}';
    }
    if (date is String) {
      try {
        final d = DateTime.parse(date);
        return '${d.day}/${d.month}/${d.year}';
      } catch (_) {
        return date;
      }
    }
    return 'N/A';
  }

  Future<void> _toggleBlockUser(String userId, bool currentlyBlocked) async {
    await _firestore.collection('users').doc(userId).update({
      'isBlocked': !currentlyBlocked,
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(currentlyBlocked ? 'Utilisateur débloqué' : 'Utilisateur bloqué')),
    );
  }

  Future<void> _confirmDeleteUser(String userId, String? email) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer l\'utilisateur $email ?'),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(false), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await _firestore.collection('users').doc(userId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Utilisateur supprimé')),
      );
    }
  }
}
