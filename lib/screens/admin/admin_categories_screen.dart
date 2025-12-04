import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminCategoriesScreen extends StatefulWidget {
  const AdminCategoriesScreen({Key? key}) : super(key: key);

  @override
  State<AdminCategoriesScreen> createState() => _AdminCategoriesScreenState();
}

class _AdminCategoriesScreenState extends State<AdminCategoriesScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Default categories from FakeStoreAPI
  final List<Map<String, dynamic>> _defaultCategories = [
    {'name': "men's clothing", 'icon': Icons.man, 'color': Colors.blue},
    {'name': "women's clothing", 'icon': Icons.woman, 'color': Colors.pink},
    {'name': "jewelery", 'icon': Icons.diamond, 'color': Colors.amber},
    {'name': "electronics", 'icon': Icons.devices, 'color': Colors.green},
  ];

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
              const Text('Gestion des Catégories', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              ElevatedButton.icon(
                onPressed: () => _showCategoryDialog(),
                icon: const Icon(Icons.add, color: Colors.white),
                label: const Text('Ajouter', style: TextStyle(color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFDB3022),
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Default Categories
          const Text('Catégories par défaut (FakeStoreAPI)', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: _defaultCategories.map((cat) => _buildCategoryCard(
              cat['name'],
              cat['icon'],
              cat['color'],
              isDefault: true,
            )).toList(),
          ),
          const SizedBox(height: 32),
          // Custom Categories from Firestore
          const Text('Catégories personnalisées', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 16),
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: _firestore.collection('categories').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                
                final categories = snapshot.data?.docs ?? [];
                
                if (categories.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.category_outlined, size: 64, color: Colors.grey[400]),
                        const SizedBox(height: 16),
                        Text('Aucune catégorie personnalisée', style: TextStyle(color: Colors.grey[600])),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => _showCategoryDialog(),
                          child: const Text('Ajouter une catégorie'),
                        ),
                      ],
                    ),
                  );
                }

                return Wrap(
                  spacing: 16,
                  runSpacing: 16,
                  children: categories.map((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    return _buildCategoryCard(
                      data['name']?.toString() ?? 'Sans nom',
                      _getIconFromString(data['icon']),
                      _getColorFromString(data['color']),
                      docId: doc.id,
                      description: data['description']?.toString(),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String name, IconData icon, Color color, {bool isDefault = false, String? docId, String? description}) {
    return Container(
      width: 200,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                child: Icon(icon, color: color, size: 24),
              ),
              const Spacer(),
              if (!isDefault) ...[
                IconButton(
                  icon: const Icon(Icons.edit, size: 18),
                  onPressed: () => _showCategoryDialog(docId: docId, name: name, description: description),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                  onPressed: () => _confirmDeleteCategory(docId!, name),
                ),
              ] else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8)),
                  child: const Text('API', style: TextStyle(fontSize: 10, color: Colors.grey)),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(name, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          if (description != null) ...[
            const SizedBox(height: 4),
            Text(description, style: TextStyle(fontSize: 12, color: Colors.grey[600]), maxLines: 2, overflow: TextOverflow.ellipsis),
          ],
        ],
      ),
    );
  }

  IconData _getIconFromString(dynamic iconData) {
    if (iconData == null) return Icons.category;
    
    // If it's already an int (icon code), return default
    if (iconData is int) return Icons.category;
    
    // Convert to string and check
    final iconName = iconData.toString();
    switch (iconName) {
      case 'shopping_bag': return Icons.shopping_bag;
      case 'sports': return Icons.sports;
      case 'home': return Icons.home;
      case 'toys': return Icons.toys;
      case 'book': return Icons.book;
      case 'music': return Icons.music_note;
      default: return Icons.category;
    }
  }

  Color _getColorFromString(dynamic colorData) {
    if (colorData == null) return Colors.grey;
    
    // If it's an int (color value), return default
    if (colorData is int) return Colors.grey;
    
    // Convert to string and check
    final colorName = colorData.toString();
    switch (colorName) {
      case 'red': return Colors.red;
      case 'blue': return Colors.blue;
      case 'green': return Colors.green;
      case 'orange': return Colors.orange;
      case 'purple': return Colors.purple;
      case 'pink': return Colors.pink;
      default: return Colors.grey;
    }
  }

  Future<void> _showCategoryDialog({String? docId, String? name, String? description}) async {
    final nameController = TextEditingController(text: name ?? '');
    final descController = TextEditingController(text: description ?? '');
    String selectedIcon = 'category';
    String selectedColor = 'blue';

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(docId == null ? 'Ajouter une catégorie' : 'Modifier la catégorie'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Nom', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descController,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedIcon,
                decoration: const InputDecoration(labelText: 'Icône', border: OutlineInputBorder()),
                items: ['category', 'shopping_bag', 'sports', 'home', 'toys', 'book', 'music']
                    .map((i) => DropdownMenuItem(value: i, child: Text(i)))
                    .toList(),
                onChanged: (v) => selectedIcon = v!,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedColor,
                decoration: const InputDecoration(labelText: 'Couleur', border: OutlineInputBorder()),
                items: ['red', 'blue', 'green', 'orange', 'purple', 'pink']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => selectedColor = v!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              final data = {
                'name': nameController.text,
                'description': descController.text,
                'icon': selectedIcon,
                'color': selectedColor,
                'createdAt': FieldValue.serverTimestamp(),
              };

              if (docId == null) {
                await _firestore.collection('categories').add(data);
              } else {
                await _firestore.collection('categories').doc(docId).update(data);
              }

              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(docId == null ? 'Catégorie ajoutée' : 'Catégorie modifiée')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDB3022)),
            child: Text(docId == null ? 'Ajouter' : 'Enregistrer', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteCategory(String docId, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer la catégorie "$name" ?'),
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
      await _firestore.collection('categories').doc(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Catégorie supprimée')),
      );
    }
  }
}
