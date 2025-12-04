import '../models/product.dart';

class AIAssistantService {
  // Parse user intent from chat message
  Map<String, dynamic> parseIntent(String message) {
    final lowerMessage = message.toLowerCase().trim();
    
    // Intent: Navigate to category
    if (_containsAny(lowerMessage, ['bijoux', 'jewelry', 'jewelery', 'bracelet', 'collier', 'bague'])) {
      return {'action': 'navigate', 'category': 'jewelery', 'response': 'Je vous montre les bijoux disponibles 💎'};
    }
    
    if (_containsAny(lowerMessage, ['homme', 'men', 'masculin', 'garcon'])) {
      return {'action': 'navigate', 'category': "men's clothing", 'response': 'Voici les vêtements pour hommes 👔'};
    }
    
    if (_containsAny(lowerMessage, ['femme', 'women', 'féminin', 'fille', 'robe', 'dress'])) {
      return {'action': 'navigate', 'category': "women's clothing", 'response': 'Voici les vêtements pour femmes 👗'};
    }
    
    if (_containsAny(lowerMessage, ['électronique', 'electronics', 'tech', 'laptop', 'phone', 'ordinateur'])) {
      return {'action': 'navigate', 'category': 'electronics', 'response': 'Découvrez nos produits électroniques 💻'};
    }
    
    // Intent: Filter by price
    if (_containsAny(lowerMessage, ['pas cher', 'cheap', 'économique', 'promo', 'discount', 'moins cher'])) {
      return {'action': 'filter', 'type': 'price', 'value': 'low', 'response': 'Je recherche les meilleurs prix pour vous 💰'};
    }
    
    if (_containsAny(lowerMessage, ['cher', 'expensive', 'luxe', 'premium', 'haut de gamme'])) {
      return {'action': 'filter', 'type': 'price', 'value': 'high', 'response': 'Voici nos produits premium 👑'};
    }
    
    // Intent: Sort by rating
    if (_containsAny(lowerMessage, ['meilleur', 'best', 'top', 'populaire', 'recommandé'])) {
      return {'action': 'sort', 'type': 'rating', 'response': 'Je vous montre les produits les mieux notés ⭐'};
    }
    
    // Intent: Gift suggestions
    if (_containsAny(lowerMessage, ['cadeau', 'gift', 'offrir', 'anniversaire', 'noël', 'fête'])) {
      return {'action': 'suggest', 'type': 'gift', 'response': 'Voici mes suggestions de cadeaux 🎁'};
    }
    
    // Intent: Show recommendations
    if (_containsAny(lowerMessage, ['recommand', 'suggest', 'conseil', 'idée', 'propose'])) {
      return {'action': 'recommendations', 'response': "Je vous montre vos recommandations personnalisées basées sur votre profil ML 🎯"};
    }
    
    // Intent: Show cart
    if (_containsAny(lowerMessage, ['panier', 'cart', 'bag', 'commande'])) {
      return {'action': 'cart', 'response': 'Voici votre panier 🛒'};
    }
    
    // Intent: Show favorites
    if (_containsAny(lowerMessage, ['favori', 'favorite', 'wishlist', 'saved', 'aimé'])) {
      return {'action': 'favorites', 'response': 'Voici vos produits favoris ❤️'};
    }
    
    // Intent: Help
    if (_containsAny(lowerMessage, ['aide', 'help', 'comment', 'quoi', 'peux-tu'])) {
      return {
        'action': 'help',
        'response': '''Je peux vous aider à :
        
🔍 Trouver des produits (ex: "montre-moi des bijoux")
💰 Filtrer par prix (ex: "produits pas chers")
⭐ Voir les meilleures ventes (ex: "meilleurs produits")
🎁 Suggestions de cadeaux (ex: "idée cadeau pour homme")
🎯 Recommandations personnalisées (ex: "recommande-moi quelque chose")
❤️ Gérer vos favoris et panier

Que puis-je faire pour vous ?'''
      };
    }
    
    // Intent: Greeting
    if (_containsAny(lowerMessage, ['bonjour', 'salut', 'hello', 'hi', 'hey', 'coucou'])) {
      return {
        'action': 'greeting',
        'response': '''Bonjour! 👋 Je suis votre assistant shopping IA.
        
Je peux vous aider à trouver le produit parfait! 
Essayez de me dire ce que vous cherchez.

Par exemple:
• "Montre-moi des bijoux"
• "Produits pas chers"
• "Meilleurs laptops"
• "Idée cadeau pour homme"'''
      };
    }
    
    // Default: Search products
    return {
      'action': 'search',
      'query': message,
      'response': 'Je recherche "$message" pour vous... 🔍'
    };
  }
  
  // Helper to check if message contains any of the keywords
  bool _containsAny(String message, List<String> keywords) {
    return keywords.any((keyword) => message.contains(keyword));
  }
  
  // Get smart suggestions based on conversation
  List<String> getSmartSuggestions(String currentMessage) {
    final lower = currentMessage.toLowerCase();
    
    if (lower.isEmpty) {
      return [
        'Montre-moi des bijoux',
        'Produits pas chers',
        'Meilleurs produits',
        'Idée cadeau'
      ];
    }
    
    if (_containsAny(lower, ['cadeau', 'gift'])) {
      return [
        'Cadeau pour homme',
        'Cadeau pour femme',
        'Cadeau pas cher',
        'Cadeau de luxe'
      ];
    }
    
    if (_containsAny(lower, ['homme', 'men'])) {
      return [
        'Vêtements homme',
        'Accessoires homme',
        'Montres homme',
        'Cadeaux homme'
      ];
    }
    
    if (_containsAny(lower, ['femme', 'women'])) {
      return [
        'Vêtements femme',
        'Bijoux femme',
        'Robes',
        'Accessoires femme'
      ];
    }
    
    return [
      'Bijoux',
      'Électronique',
      'Vêtements',
      'Meilleurs produits'
    ];
  }
  
  // Filter products based on AI intent
  List<Product> filterProducts(List<Product> products, Map<String, dynamic> intent) {
    if (intent['action'] == 'filter' && intent['type'] == 'price') {
      if (intent['value'] == 'low') {
        return products.where((p) => p.price < 50).toList()
          ..sort((a, b) => a.price.compareTo(b.price));
      } else if (intent['value'] == 'high') {
        return products.where((p) => p.price >= 50).toList()
          ..sort((a, b) => b.price.compareTo(a.price));
      }
    }
    
    if (intent['action'] == 'sort' && intent['type'] == 'rating') {
      return products..sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
    }
    
    if (intent['action'] == 'navigate' && intent['category'] != null) {
      return products.where((p) => p.category == intent['category']).toList();
    }
    
    if (intent['action'] == 'search' && intent['query'] != null) {
      final query = intent['query'].toString().toLowerCase();
      return products.where((p) => 
        p.title.toLowerCase().contains(query) ||
        p.description.toLowerCase().contains(query) ||
        p.category.toLowerCase().contains(query)
      ).toList();
    }
    
    if (intent['action'] == 'suggest' && intent['type'] == 'gift') {
      // Gift suggestions: high rated, mid-price range
      return products.where((p) => 
        p.rating.rate >= 4.0 && p.price >= 20 && p.price <= 200
      ).toList()..sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
    }
    
    return products;
  }
}
