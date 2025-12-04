import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AdminReviewsScreen extends StatefulWidget {
  const AdminReviewsScreen({Key? key}) : super(key: key);

  @override
  State<AdminReviewsScreen> createState() => _AdminReviewsScreenState();
}

class _AdminReviewsScreenState extends State<AdminReviewsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  String _searchQuery = '';
  String _filterRating = 'all';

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
              const Text('Gestion des Avis', style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              Row(
                children: [
                  // Filter by rating
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey[300]!),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _filterRating,
                        items: [
                          const DropdownMenuItem(value: 'all', child: Text('Toutes les notes')),
                          ...List.generate(5, (i) => DropdownMenuItem(
                            value: '${5 - i}',
                            child: Row(
                              children: [
                                ...List.generate(5 - i, (_) => const Icon(Icons.star, size: 16, color: Colors.amber)),
                                Text(' (${5 - i})'),
                              ],
                            ),
                          )),
                        ],
                        onChanged: (v) => setState(() => _filterRating = v!),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  SizedBox(
                    width: 300,
                    child: TextField(
                      onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
                      decoration: InputDecoration(
                        hintText: 'Rechercher par utilisateur...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          // Stats
          Row(
            children: [
              _buildStatCard('Total Avis', '0', Icons.comment, Colors.blue),
              const SizedBox(width: 16),
              _buildStatCard('Note Moyenne', '0.0', Icons.star, Colors.amber),
              const SizedBox(width: 16),
              _buildStatCard('Avis Positifs', '0', Icons.thumb_up, Colors.green),
              const SizedBox(width: 16),
              _buildStatCard('Avis Négatifs', '0', Icons.thumb_down, Colors.red),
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
                stream: _firestore.collection('reviews').orderBy('createdAt', descending: true).snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    return Center(child: Text('Erreur: ${snapshot.error}'));
                  }
                  
                  final reviews = snapshot.data?.docs ?? [];
                  
                  // Apply filters
                  final filteredReviews = reviews.where((doc) {
                    final data = doc.data() as Map<String, dynamic>;
                    final userName = (data['userName'] ?? '').toString().toLowerCase();
                    final comment = (data['comment'] ?? '').toString().toLowerCase();
                    final rating = data['rating']?.toString() ?? '0';
                    
                    final matchesSearch = userName.contains(_searchQuery) || comment.contains(_searchQuery);
                    final matchesRating = _filterRating == 'all' || rating == _filterRating;
                    
                    return matchesSearch && matchesRating;
                  }).toList();

                  if (filteredReviews.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.comment_outlined, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text('Aucun avis trouvé', style: TextStyle(color: Colors.grey[600])),
                        ],
                      ),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: filteredReviews.length,
                    separatorBuilder: (_, __) => const Divider(),
                    itemBuilder: (ctx, i) {
                      final doc = filteredReviews[i];
                      final data = doc.data() as Map<String, dynamic>;
                      return _buildReviewItem(doc.id, data);
                    },
                  );
                },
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
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReviewItem(String docId, Map<String, dynamic> data) {
    final rating = (data['rating'] as num?)?.toInt() ?? 0;
    final userName = data['userName'] ?? 'Anonyme';
    final comment = data['comment'] ?? '';
    final productId = data['productId'] ?? 'N/A';
    final createdAt = data['createdAt'];

    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Avatar
          CircleAvatar(
            backgroundColor: Colors.blue.withOpacity(0.1),
            child: Text(userName[0].toUpperCase(), style: const TextStyle(color: Colors.blue)),
          ),
          const SizedBox(width: 16),
          // Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(userName, style: const TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(width: 8),
                    ...List.generate(5, (i) => Icon(
                      i < rating ? Icons.star : Icons.star_border,
                      size: 16,
                      color: Colors.amber,
                    )),
                    const Spacer(),
                    Text(_formatDate(createdAt), style: TextStyle(color: Colors.grey[500], fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 4),
                Text('Produit ID: $productId', style: TextStyle(color: Colors.grey[600], fontSize: 12)),
                const SizedBox(height: 8),
                Text(comment, style: const TextStyle(fontSize: 14)),
              ],
            ),
          ),
          const SizedBox(width: 16),
          // Actions
          IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            tooltip: 'Supprimer cet avis',
            onPressed: () => _confirmDeleteReview(docId, userName),
          ),
        ],
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '';
    if (date is Timestamp) {
      final d = date.toDate();
      return '${d.day}/${d.month}/${d.year} ${d.hour}:${d.minute.toString().padLeft(2, '0')}';
    }
    return '';
  }

  Future<void> _confirmDeleteReview(String docId, String userName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer l\'avis de "$userName" ?'),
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
      await _firestore.collection('reviews').doc(docId).delete();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Avis supprimé')),
      );
    }
  }
}
