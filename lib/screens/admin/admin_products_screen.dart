import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../services/api_service.dart';
import '../../models/product.dart';

class AdminProductsScreen extends StatefulWidget {
  const AdminProductsScreen({Key? key}) : super(key: key);

  @override
  State<AdminProductsScreen> createState() => _AdminProductsScreenState();
}

class _AdminProductsScreenState extends State<AdminProductsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final ApiService _api = ApiService();
  List<Product> _apiProducts = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts() async {
    try {
      final products = await _api.fetchProducts();
      setState(() {
        _apiProducts = products;
        _loading = false;
      });
    } catch (e) {
      setState(() => _loading = false);
    }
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
              const Text('Gestion des Produits', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  SizedBox(
                    width: 300,
                    child: TextField(
                      onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                      decoration: InputDecoration(
                        hintText: 'Rechercher un produit...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    onPressed: () => _showProductDialog(),
                    icon: const Icon(Icons.add, color: Colors.white),
                    label: const Text('Ajouter', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDB3022),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    ),
                  ),
                ],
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
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : _buildProductsTable(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductsTable() {
    final filteredProducts = _apiProducts.where((p) {
      return p.title.toLowerCase().contains(_searchQuery) ||
             p.category.toLowerCase().contains(_searchQuery);
    }).toList();

    if (filteredProducts.isEmpty) {
      return const Center(child: Text('Aucun produit trouvé'));
    }

    return SingleChildScrollView(
      child: DataTable(
        columnSpacing: 20,
        columns: const [
          DataColumn(label: Text('Image', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Titre', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Catégorie', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Prix', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Note', style: TextStyle(fontWeight: FontWeight.bold))),
          DataColumn(label: Text('Actions', style: TextStyle(fontWeight: FontWeight.bold))),
        ],
        rows: filteredProducts.map((product) {
          return DataRow(cells: [
            DataCell(
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.network(product.image, width: 50, height: 50, fit: BoxFit.cover),
              ),
            ),
            DataCell(SizedBox(width: 200, child: Text(product.title, maxLines: 2, overflow: TextOverflow.ellipsis))),
            DataCell(Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.blue.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Text(product.category, style: const TextStyle(color: Colors.blue, fontSize: 12)),
            )),
            DataCell(Text('${product.price.toStringAsFixed(2)} DT', style: const TextStyle(fontWeight: FontWeight.bold))),
            DataCell(Row(
              children: [
                const Icon(Icons.star, color: Colors.amber, size: 16),
                Text(' ${product.rating.rate}'),
              ],
            )),
            DataCell(Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.edit, color: Colors.blue),
                  tooltip: 'Modifier',
                  onPressed: () => _showProductDialog(product: product),
                ),
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  tooltip: 'Supprimer',
                  onPressed: () => _confirmDeleteProduct(product),
                ),
              ],
            )),
          ]);
        }).toList(),
      ),
    );
  }

  Future<void> _showProductDialog({Product? product}) async {
    final titleController = TextEditingController(text: product?.title ?? '');
    final descController = TextEditingController(text: product?.description ?? '');
    final priceController = TextEditingController(text: product?.price.toString() ?? '');
    final imageController = TextEditingController(text: product?.image ?? '');
    String selectedCategory = product?.category ?? "men's clothing";

    final categories = ["men's clothing", "women's clothing", "jewelery", "electronics"];

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(product == null ? 'Ajouter un produit' : 'Modifier le produit'),
        content: SizedBox(
          width: 500,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Titre', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descController,
                  maxLines: 3,
                  decoration: const InputDecoration(labelText: 'Description', border: OutlineInputBorder()),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Prix', border: OutlineInputBorder(), prefixText: '\DT '),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  decoration: const InputDecoration(labelText: 'Catégorie', border: OutlineInputBorder()),
                  items: categories.map((c) => DropdownMenuItem(value: c, child: Text(c))).toList(),
                  onChanged: (v) => selectedCategory = v!,
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: imageController,
                  decoration: const InputDecoration(labelText: 'URL Image', border: OutlineInputBorder()),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(ctx).pop(), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              // Save to Firestore (for custom products)
              final productData = {
                'title': titleController.text,
                'description': descController.text,
                'price': double.tryParse(priceController.text) ?? 0,
                'category': selectedCategory,
                'image': imageController.text,
                'rating': {'rate': 0.0, 'count': 0},
                'createdAt': FieldValue.serverTimestamp(),
              };

              if (product == null) {
                await _firestore.collection('products').add(productData);
              } else {
                await _firestore.collection('products').doc('${product.id}').set(productData);
              }

              Navigator.of(ctx).pop();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(product == null ? 'Produit ajouté' : 'Produit modifié')),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDB3022)),
            child: Text(product == null ? 'Ajouter' : 'Enregistrer', style: const TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteProduct(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer "${product.title}" ?'),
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
      // Note: Can't delete from FakeStoreAPI, but can delete from Firestore
      await _firestore.collection('products').doc('${product.id}').delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produit supprimé de la base locale')),
      );
    }
  }
}
