import 'package:flutter/material.dart';
import '../services/ai_assistant_service.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import '../screens/product_detail_screen.dart';
import '../screens/category_screen.dart';
import '../screens/cart_screen.dart';
import '../screens/favorites_screen.dart';
import '../screens/ai_recommendations_screen.dart';

class AIAssistantDialog extends StatefulWidget {
  const AIAssistantDialog({Key? key}) : super(key: key);

  @override
  State<AIAssistantDialog> createState() => _AIAssistantDialogState();
}

class _AIAssistantDialogState extends State<AIAssistantDialog> with SingleTickerProviderStateMixin {
  final AIAssistantService _aiService = AIAssistantService();
  final ApiService _apiService = ApiService();
  final TextEditingController _messageController = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeIn,
    );
    _animationController.forward();
    
    // Welcome message
    _addMessage('assistant', '''Bonjour! 👋 Je suis votre assistant shopping IA.

Comment puis-je vous aider aujourd'hui?

Exemples:
• "Montre-moi des bijoux"
• "Produits pas chers"
• "Meilleurs produits"
• "Idée cadeau pour homme"''');
  }

  @override
  void dispose() {
    _messageController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  void _addMessage(String sender, String text) {
    setState(() {
      _messages.add({
        'sender': sender,
        'text': text,
        'timestamp': DateTime.now(),
      });
    });
  }

  Future<void> _handleMessage(String message) async {
    if (message.trim().isEmpty) return;

    // Add user message
    _addMessage('user', message);
    _messageController.clear();

    setState(() => _isLoading = true);

    // Simulate thinking delay
    await Future.delayed(const Duration(milliseconds: 500));

    // Parse intent
    final intent = _aiService.parseIntent(message);
    
    // Add AI response
    _addMessage('assistant', intent['response'] ?? 'Je traite votre demande...');

    setState(() => _isLoading = false);

    // Execute action
    await Future.delayed(const Duration(milliseconds: 800));
    _executeAction(intent);
  }

  Future<void> _executeAction(Map<String, dynamic> intent) async {
    final action = intent['action'];

    if (action == 'navigate') {
      final category = intent['category'];
      Navigator.pop(context);
      Navigator.pushNamed(
        context,
        CategoryScreen.routeName,
        arguments: category,
      );
    } else if (action == 'cart') {
      Navigator.pop(context);
      Navigator.pushNamed(context, CartScreen.routeName);
    } else if (action == 'favorites') {
      Navigator.pop(context);
      Navigator.pushNamed(context, FavoritesScreen.routeName);
    } else if (action == 'recommendations') {
      Navigator.pop(context);
      Navigator.pushNamed(context, AIRecommendationsScreen.routeName);
    } else if (action == 'filter' || action == 'sort' || action == 'search' || action == 'suggest') {
      // Show filtered products
      final products = await _apiService.fetchProducts();
      final filtered = _aiService.filterProducts(products, intent);
      
      if (filtered.isEmpty) {
        _addMessage('assistant', 'Désolé, je n\'ai trouvé aucun produit correspondant 😔');
      } else {
        _addMessage('assistant', 'J\'ai trouvé ${filtered.length} produit${filtered.length > 1 ? 's' : ''} pour vous! 🎉');
        _showProductResults(filtered);
      }
    }
  }

  void _showProductResults(List<Product> products) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 8),
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.smart_toy, color: Color(0xFF6B4EFF)),
                    const SizedBox(width: 8),
                    Text(
                      '${products.length} résultat${products.length > 1 ? 's' : ''}',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  padding: const EdgeInsets.all(16),
                  itemCount: products.length,
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            product.image,
                            width: 60,
                            height: 60,
                            fit: BoxFit.cover,
                          ),
                        ),
                        title: Text(
                          product.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text('DT ${product.price.toStringAsFixed(0)}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.star, color: Colors.amber, size: 16),
                            const SizedBox(width: 4),
                            Text(product.rating.rate.toStringAsFixed(1)),
                          ],
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pop(context);
                          Navigator.pushNamed(
                            context,
                            ProductDetailScreen.routeName,
                            arguments: product,
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        child: Container(
          height: MediaQuery.of(context).size.height * 0.8,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Colors.white, Color(0xFFF5F3FF)],
            ),
          ),
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6B4EFF), Color(0xFF9B7EFF)],
                  ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.smart_toy, color: Colors.white, size: 24),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'AI Shopping Assistant',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            'Powered by Machine Learning',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              
              // Messages
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: _messages.length,
                  itemBuilder: (context, index) {
                    final message = _messages[index];
                    final isUser = message['sender'] == 'user';
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (!isUser) ...[
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF6B4EFF), Color(0xFF9B7EFF)],
                                ),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.smart_toy, color: Colors.white, size: 20),
                            ),
                            const SizedBox(width: 8),
                          ],
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                              decoration: BoxDecoration(
                                color: isUser ? const Color(0xFF6B4EFF) : Colors.grey[200],
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                message['text'],
                                style: TextStyle(
                                  color: isUser ? Colors.white : Colors.black87,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                          if (isUser) ...[
                            const SizedBox(width: 8),
                            const CircleAvatar(
                              radius: 16,
                              child: Icon(Icons.person, size: 20),
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ),
              
              // Loading indicator
              if (_isLoading)
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    children: [
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.grey[600]!),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const Text('L\'IA réfléchit...'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              
              // Smart suggestions
              if (!_isLoading && _messages.isNotEmpty)
                Container(
                  height: 50,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: _aiService.getSmartSuggestions(_messageController.text).map((suggestion) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ActionChip(
                          label: Text(suggestion),
                          onPressed: () => _handleMessage(suggestion),
                          backgroundColor: Colors.white,
                          side: const BorderSide(color: Color(0xFF6B4EFF)),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              
              // Input
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _messageController,
                        decoration: InputDecoration(
                          hintText: 'Demandez ce que vous voulez...',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        ),
                        onSubmitted: _handleMessage,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFF6B4EFF), Color(0xFF9B7EFF)],
                        ),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.send, color: Colors.white),
                        onPressed: () => _handleMessage(_messageController.text),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
