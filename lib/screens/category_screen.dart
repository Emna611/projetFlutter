import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../models/product.dart';
import 'product_detail_screen.dart';

class CategoryScreen extends StatefulWidget {
  static const routeName = '/category';
  const CategoryScreen({Key? key}) : super(key: key);

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> with SingleTickerProviderStateMixin {
  final ApiService _api = ApiService();
  late Future<List<Product>> _products;
  late TabController _tabController;
  String? _selectedMainCategory;

  // Catégories principales avec leurs sous-catégories
  final Map<String, List<String>> _subCategories = {
    'Women': [
      'Tops',
      'Shirts & Blouses',
      'Cardigans & Sweaters',
      'Knitwear',
      'Blazers',
      'Outerwear',
      'Pants',
      'Jeans',
      'Shorts',
      'Skirts',
      'Dresses',
    ],
    'Men': [
      'T-Shirts',
      'Shirts',
      'Pants',
      'Jeans',
      'Shorts',
      'Jackets',
      'Sweaters',
      'Suits',
      'Activewear',
    ],
    'Kids': [
      'Girls',
      'Boys',
      'Baby',
      'Shoes',
      'Accessories',
    ],
  };

  // Catégories avec images (pour la vue principale)
  final List<Map<String, String>> _mainCategories = [
    {
      'name': 'New',
      'image': 'https://images.unsplash.com/photo-1515886657613-9f3515b0c78f?w=400',
    },
    {
      'name': 'Clothes',
      'image': 'https://images.unsplash.com/photo-1485968579169-3d5ebb738305?w=400',
    },
    {
      'name': 'Shoes',
      'image': 'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=400',
    },
    {
      'name': 'Accesories',
      'image': 'https://images.unsplash.com/photo-1611085583191-a3b181a88401?w=400',
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _products = _api.fetchProducts();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Si une catégorie principale est sélectionnée, afficher les sous-catégories
    if (_selectedMainCategory != null) {
      return _buildSubCategoryScreen();
    }

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          'Categories',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          labelColor: Colors.black,
          unselectedLabelColor: Colors.grey,
          indicatorColor: const Color(0xFFDB3022),
          indicatorWeight: 3,
          tabs: const [
            Tab(text: 'Women'),
            Tab(text: 'Men'),
            Tab(text: 'Kids'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildCategoryContent('Women'),
          _buildCategoryContent('Men'),
          _buildCategoryContent('Kids'),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  Widget _buildCategoryContent(String gender) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Summer Sales Banner
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.symmetric(vertical: 24),
            decoration: BoxDecoration(
              color: const Color(0xFFDB3022),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Column(
                children: [
                  Text(
                    'SUMMER SALES',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Up to 50% off',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Main Categories with Images
          ..._mainCategories.map((cat) => _buildCategoryTile(cat['name']!, cat['image']!)),
        ],
      ),
    );
  }

  Widget _buildCategoryTile(String name, String imageUrl) {
    return InkWell(
      onTap: () {
        setState(() {
          _selectedMainCategory = name;
        });
      },
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        height: 100,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    name,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: ClipRRect(
                borderRadius: const BorderRadius.horizontal(right: Radius.circular(12)),
                child: Image.network(
                  imageUrl,
                  height: 100,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    height: 100,
                    color: Colors.grey[200],
                    child: const Icon(Icons.image, size: 40),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubCategoryScreen() {
    final currentTab = _tabController.index;
    final gender = ['Women', 'Men', 'Kids'][currentTab];
    final subCats = _subCategories[gender] ?? [];

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () {
            setState(() {
              _selectedMainCategory = null;
            });
          },
        ),
        title: const Text(
          'Categories',
          style: TextStyle(color: Colors.black, fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          // View All Items Button
          Container(
            margin: const EdgeInsets.all(16),
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _showAllProducts(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDB3022),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(25),
                ),
              ),
              child: const Text(
                'VIEW ALL ITEMS',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),

          // Choose category label
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Choose category',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Sub-categories list
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: subCats.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(
                    subCats[index],
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                  ),
                  onTap: () => _showProductsBySubCategory(subCats[index]),
                );
              },
            ),
          ),
        ],
      ),
      bottomNavigationBar: _buildBottomNav(),
    );
  }

  void _showAllProducts() {
    final currentTab = _tabController.index;
    final gender = ['Women', 'Men', 'Kids'][currentTab];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductCatalogScreen(
          categoryTitle: "$gender's Collection",
          productsFuture: _products,
          subCategory: 'All',
        ),
      ),
    );
  }

  void _showProductsBySubCategory(String subCategory) {
    final currentTab = _tabController.index;
    final gender = ['Women', 'Men', 'Kids'][currentTab];
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ProductCatalogScreen(
          categoryTitle: "$gender's $subCategory",
          productsFuture: _products,
          subCategory: subCategory,
        ),
      ),
    );
  }

  Widget _buildBottomNav() {
    return BottomNavigationBar(
      currentIndex: 1,
      selectedItemColor: const Color(0xFFDB3022),
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      onTap: (i) {
        if (i == 0) Navigator.of(context).pushReplacementNamed('/home');
        if (i == 2) Navigator.of(context).pushNamed('/cart');
        if (i == 4) Navigator.of(context).pushNamed('/profile');
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Shop'),
        BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: 'Bag'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Favorites'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
      ],
    );
  }
}

// Écran catalogue de produits avec vue liste/grille
class ProductCatalogScreen extends StatefulWidget {
  final String categoryTitle;
  final Future<List<Product>> productsFuture;
  final String subCategory;

  const ProductCatalogScreen({
    Key? key,
    required this.categoryTitle,
    required this.productsFuture,
    required this.subCategory,
  }) : super(key: key);

  @override
  State<ProductCatalogScreen> createState() => _ProductCatalogScreenState();
}

class _ProductCatalogScreenState extends State<ProductCatalogScreen> {
  bool _isGridView = false;
  String _selectedFilter = 'All';
  String _sortBy = 'Price: lowest to high';
  Set<int> _favorites = {};
  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  
  // Filtres actifs
  RangeValues _priceRange = const RangeValues(0, 500);
  int _selectedColorIndex = -1; // -1 = tous
  String _selectedSize = 'All';
  String _selectedCategory = 'All';
  Set<String> _selectedBrands = {};
  String _searchQuery = '';

  final List<String> _filterTags = [
    'All',
    'T-shirts',
    'Crop tops',
    'Blouses',
    'Sleeveless',
    'Shirts',
  ];

  // Appliquer tous les filtres et le tri
  void _applyFiltersAndSort() {
    // Commencer avec tous les produits
    _filteredProducts = List.from(_allProducts);
    
    // Filtre par recherche
    if (_searchQuery.isNotEmpty) {
      _filteredProducts = _filteredProducts.where((p) =>
        p.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        p.category.toLowerCase().contains(_searchQuery.toLowerCase())
      ).toList();
    }
    
    // Filtre par tag
    if (_selectedFilter != 'All') {
      _filteredProducts = _filteredProducts.where((p) =>
        p.title.toLowerCase().contains(_selectedFilter.toLowerCase()) ||
        p.category.toLowerCase().contains(_selectedFilter.toLowerCase())
      ).toList();
    }
    
    // Filtre par prix
    _filteredProducts = _filteredProducts.where((p) =>
      p.price >= _priceRange.start && p.price <= _priceRange.end
    ).toList();
    
    // Filtre par catégorie
    if (_selectedCategory != 'All') {
      _filteredProducts = _filteredProducts.where((p) =>
        p.category.toLowerCase().contains(_selectedCategory.toLowerCase())
      ).toList();
    }
    
    // Appliquer le tri
    switch (_sortBy) {
      case 'Popular':
        _filteredProducts.sort((a, b) => b.rating.count.compareTo(a.rating.count));
        break;
      case 'Newest':
        _filteredProducts.sort((a, b) => b.id.compareTo(a.id));
        break;
      case 'Customer review':
        _filteredProducts.sort((a, b) => b.rating.rate.compareTo(a.rating.rate));
        break;
      case 'Price: lowest to high':
        _filteredProducts.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'Price: highest to low':
        _filteredProducts.sort((a, b) => b.price.compareTo(a.price));
        break;
    }
  }

  // Trier les produits selon l'option sélectionnée (pour compatibilité)
  void _sortProducts() {
    _applyFiltersAndSort();
  }
  
  void _showSearchDialog() {
    showDialog(
      context: context,
      builder: (context) {
        String tempQuery = _searchQuery;
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: const Text('Search Products'),
          content: TextField(
            autofocus: true,
            decoration: InputDecoration(
              hintText: 'Search by name or category...',
              prefixIcon: const Icon(Icons.search),
              filled: true,
              fillColor: Colors.grey[100],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onChanged: (value) => tempQuery = value,
            controller: TextEditingController(text: _searchQuery),
          ),
          actions: [
            TextButton(
              onPressed: () {
                setState(() {
                  _searchQuery = '';
                  _applyFiltersAndSort();
                });
                Navigator.pop(context);
              },
              child: const Text('Clear', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () {
                setState(() {
                  _searchQuery = tempQuery;
                  _applyFiltersAndSort();
                });
                Navigator.pop(context);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFDB3022),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              child: const Text('Search', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: _isGridView
            ? Text(
                widget.categoryTitle,
                style: const TextStyle(color: Colors.black, fontWeight: FontWeight.w600, fontSize: 18),
              )
            : null,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.search, color: Colors.black),
            onPressed: _showSearchDialog,
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: widget.productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Erreur: ${snapshot.error}'));
          }
          
          // Initialiser et trier les produits
          if (snapshot.data != null && _allProducts.isEmpty) {
            _allProducts = List.from(snapshot.data!);
            _filteredProducts = List.from(_allProducts);
            _applyFiltersAndSort();
          }
          
          final products = _filteredProducts.isNotEmpty || _allProducts.isNotEmpty 
              ? _filteredProducts 
              : (snapshot.data ?? []);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Title (only in list view)
              if (!_isGridView)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                  child: Text(
                    widget.categoryTitle,
                    style: const TextStyle(
                      fontSize: 34,
                      fontWeight: FontWeight.bold,
                      color: Colors.black,
                    ),
                  ),
                ),

              // Filter Tags
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filterTags.length,
                  itemBuilder: (context, index) {
                    final tag = _filterTags[index];
                    final isSelected = _selectedFilter == tag;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(tag),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() {
                            _selectedFilter = tag;
                            _applyFiltersAndSort();
                          });
                        },
                        backgroundColor: Colors.black,
                        selectedColor: Colors.black,
                        labelStyle: TextStyle(
                          color: isSelected ? Colors.white : Colors.white70,
                          fontSize: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        showCheckmark: false,
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                      ),
                    );
                  },
                ),
              ),
              
              // Search indicator
              if (_searchQuery.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Chip(
                    label: Text('Search: "$_searchQuery"'),
                    deleteIcon: const Icon(Icons.close, size: 18),
                    onDeleted: () {
                      setState(() {
                        _searchQuery = '';
                        _applyFiltersAndSort();
                      });
                    },
                    backgroundColor: Colors.grey[200],
                  ),
                ),

              const SizedBox(height: 16),

              // Filters Row
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    // Filters button
                    InkWell(
                      onTap: () => _showFiltersBottomSheet(context),
                      child: const Row(
                        children: [
                          Icon(Icons.tune, size: 20, color: Colors.black),
                          SizedBox(width: 4),
                          Text('Filters', style: TextStyle(color: Colors.black)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    // Sort button
                    Expanded(
                      child: InkWell(
                        onTap: () => _showSortBottomSheet(context),
                        child: Row(
                          children: [
                            const Icon(Icons.swap_vert, size: 20, color: Colors.black),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                _sortBy,
                                style: const TextStyle(color: Colors.black),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // View toggle
                    IconButton(
                      icon: Icon(
                        _isGridView ? Icons.view_list : Icons.grid_view,
                        color: Colors.black,
                      ),
                      onPressed: () {
                        setState(() {
                          _isGridView = !_isGridView;
                        });
                      },
                    ),
                  ],
                ),
              ),
              
              // Results count
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Text(
                  '${products.length} items found',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ),

              // Products List/Grid
              Expanded(
                child: products.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.search_off, size: 64, color: Colors.grey[400]),
                            const SizedBox(height: 16),
                            Text(
                              'No products found',
                              style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Try adjusting your filters',
                              style: TextStyle(fontSize: 14, color: Colors.grey[400]),
                            ),
                          ],
                        ),
                      )
                    : _isGridView
                        ? _buildGridView(products)
                        : _buildListView(products),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildListView(List<Product> products) {
    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final isFavorite = _favorites.contains(product.id);
        final hasDiscount = index % 3 == 0; // Simulate some products with discount
        final discountPercent = 20;
        
        return GestureDetector(
          onTap: () => Navigator.of(context).pushNamed(
            ProductDetailScreen.routeName,
            arguments: product,
          ),
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Product Image
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        product.image,
                        width: 104,
                        height: 104,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          width: 104,
                          height: 104,
                          color: Colors.grey[200],
                          child: const Icon(Icons.image, size: 40),
                        ),
                      ),
                    ),
                    if (hasDiscount)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDB3022),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '-$discountPercent%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                // Product Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        product.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: Colors.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        product.category,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      // Rating
                      Row(
                        children: [
                          ...List.generate(
                            5,
                            (i) => Icon(
                              i < product.rating.rate.floor() ? Icons.star : Icons.star_border,
                              size: 14,
                              color: Colors.amber,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '(${product.rating.count})',
                            style: TextStyle(fontSize: 10, color: Colors.grey[600]),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      // Price
                      Row(
                        children: [
                          if (hasDiscount) ...[
                            Text(
                              'DT ${(product.price * 1.25).toStringAsFixed(0)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[500],
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            const SizedBox(width: 4),
                          ],
                          Text(
                            'DT ${product.price.toStringAsFixed(0)}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: hasDiscount ? const Color(0xFFDB3022) : Colors.black,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Favorite Button
                IconButton(
                  icon: Icon(
                    isFavorite ? Icons.favorite : Icons.favorite_border,
                    color: isFavorite ? const Color(0xFFDB3022) : Colors.grey,
                  ),
                  onPressed: () {
                    setState(() {
                      if (isFavorite) {
                        _favorites.remove(product.id);
                      } else {
                        _favorites.add(product.id);
                      }
                    });
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGridView(List<Product> products) {
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.55,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        final isFavorite = _favorites.contains(product.id);
        final hasDiscount = index % 3 == 0;
        final discountPercent = 20;

        return GestureDetector(
          onTap: () => Navigator.of(context).pushNamed(
            ProductDetailScreen.routeName,
            arguments: product,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Product Image
              Expanded(
                child: Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        product.image,
                        width: double.infinity,
                        fit: BoxFit.cover,
                        errorBuilder: (c, e, s) => Container(
                          color: Colors.grey[200],
                          child: const Icon(Icons.image, size: 50),
                        ),
                      ),
                    ),
                    if (hasDiscount)
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDB3022),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            '-$discountPercent%',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      bottom: 8,
                      right: 8,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                            ),
                          ],
                        ),
                        child: IconButton(
                          icon: Icon(
                            isFavorite ? Icons.favorite : Icons.favorite_border,
                            size: 20,
                            color: isFavorite ? const Color(0xFFDB3022) : Colors.grey,
                          ),
                          onPressed: () {
                            setState(() {
                              if (isFavorite) {
                                _favorites.remove(product.id);
                              } else {
                                _favorites.add(product.id);
                              }
                            });
                          },
                          padding: const EdgeInsets.all(8),
                          constraints: const BoxConstraints(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              // Rating
              Row(
                children: [
                  ...List.generate(
                    5,
                    (i) => Icon(
                      i < product.rating.rate.floor() ? Icons.star : Icons.star_border,
                      size: 14,
                      color: Colors.amber,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '(${product.rating.count})',
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              // Brand
              Text(
                product.category,
                style: TextStyle(fontSize: 11, color: Colors.grey[600]),
              ),
              // Title
              Text(
                product.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
              ),
              // Price
              Row(
                children: [
                  if (hasDiscount) ...[
                    Text(
                      'DT ${(product.price * 1.25).toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    const SizedBox(width: 4),
                  ],
                  Text(
                    'DT ${product.price.toStringAsFixed(0)}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: hasDiscount ? const Color(0xFFDB3022) : Colors.black,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  void _showFiltersBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => FiltersBottomSheet(
        initialPriceRange: _priceRange,
        initialColorIndex: _selectedColorIndex,
        initialSize: _selectedSize,
        initialCategory: _selectedCategory,
        initialBrands: _selectedBrands,
      ),
    ).then((result) {
      if (result != null && result is Map) {
        setState(() {
          _priceRange = result['priceRange'] ?? _priceRange;
          _selectedColorIndex = result['color'] ?? _selectedColorIndex;
          _selectedSize = result['size'] ?? _selectedSize;
          _selectedCategory = result['category'] ?? _selectedCategory;
          _selectedBrands = result['brands'] ?? _selectedBrands;
          _applyFiltersAndSort();
        });
      }
    });
  }

  void _showSortBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Handle bar
              Container(
                width: 60,
                height: 6,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Sort by',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              _sortOption('Popular'),
              _sortOption('Newest'),
              _sortOption('Customer review'),
              _sortOption('Price: lowest to high'),
              _sortOption('Price: highest to low'),
            ],
          ),
        );
      },
    );
  }

  Widget _sortOption(String option) {
    final isSelected = _sortBy == option;
    return InkWell(
      onTap: () {
        setState(() {
          _sortBy = option;
          _sortProducts(); // Appliquer le tri
        });
        Navigator.pop(context);
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFFDB3022) : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          option,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 16,
            color: isSelected ? Colors.white : Colors.black,
            fontWeight: isSelected ? FontWeight.w500 : FontWeight.normal,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return BottomNavigationBar(
      currentIndex: 1,
      selectedItemColor: const Color(0xFFDB3022),
      unselectedItemColor: Colors.grey,
      type: BottomNavigationBarType.fixed,
      onTap: (i) {
        if (i == 0) Navigator.of(context).pushReplacementNamed('/home');
        if (i == 2) Navigator.of(context).pushNamed('/cart');
        if (i == 4) Navigator.of(context).pushNamed('/profile');
      },
      items: const [
        BottomNavigationBarItem(icon: Icon(Icons.home_outlined), label: 'Home'),
        BottomNavigationBarItem(icon: Icon(Icons.shopping_cart), label: 'Shop'),
        BottomNavigationBarItem(icon: Icon(Icons.shopping_bag_outlined), label: 'Bag'),
        BottomNavigationBarItem(icon: Icon(Icons.favorite_border), label: 'Favorites'),
        BottomNavigationBarItem(icon: Icon(Icons.person_outline), label: 'Profile'),
      ],
    );
  }
}

// Écran grille de produits (ancien, gardé pour compatibilité)
class ProductGridScreen extends StatelessWidget {
  final String title;
  final Future<List<Product>> productsFuture;

  const ProductGridScreen({
    Key? key,
    required this.title,
    required this.productsFuture,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ProductCatalogScreen(
      categoryTitle: title,
      productsFuture: productsFuture,
      subCategory: 'All',
    );
  }
}

// Filters Bottom Sheet Widget
class FiltersBottomSheet extends StatefulWidget {
  final RangeValues initialPriceRange;
  final int initialColorIndex;
  final String initialSize;
  final String initialCategory;
  final Set<String> initialBrands;

  const FiltersBottomSheet({
    Key? key,
    this.initialPriceRange = const RangeValues(0, 500),
    this.initialColorIndex = -1,
    this.initialSize = 'All',
    this.initialCategory = 'All',
    this.initialBrands = const {},
  }) : super(key: key);

  @override
  State<FiltersBottomSheet> createState() => _FiltersBottomSheetState();
}

class _FiltersBottomSheetState extends State<FiltersBottomSheet> {
  late RangeValues _priceRange;
  late int _selectedColorIndex;
  late String _selectedSize;
  late String _selectedCategory;
  late Set<String> _selectedBrands;

  final List<Color> _colors = [
    const Color(0xFF020202),
    const Color(0xFFF6F6F6),
    const Color(0xFFB82222),
    const Color(0xFFBEA9A9),
    const Color(0xFFE2BB8D),
    const Color(0xFF151867),
  ];

  final List<String> _sizes = ['All', 'XS', 'S', 'M', 'L', 'XL'];
  final List<String> _categories = ['All', 'Women', 'Men', 'Boys', 'Girls'];
  final List<String> _brands = [
    'adidas',
    'adidas Originals',
    'Blend',
    'Boutique Moschino',
    'Champion',
    'Diesel',
    'Jack & Jones',
    'Naf Naf',
    'Red Valentino',
    's.Oliver',
  ];

  // Min et max pour le slider de prix
  static const double _minPrice = 0;
  static const double _maxPrice = 500;

  @override
  void initState() {
    super.initState();
    // S'assurer que les valeurs sont dans les limites
    _priceRange = RangeValues(
      widget.initialPriceRange.start.clamp(_minPrice, _maxPrice),
      widget.initialPriceRange.end.clamp(_minPrice, _maxPrice),
    );
    _selectedColorIndex = widget.initialColorIndex;
    _selectedSize = widget.initialSize;
    _selectedCategory = widget.initialCategory;
    _selectedBrands = Set.from(widget.initialBrands);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                // Handle bar
                Container(
                  width: 60,
                  height: 6,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Filters',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
          ),
          
          // Content
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Price Range
                  const Text(
                    'Price range',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'DT ${_priceRange.start.toInt()}',
                        style: const TextStyle(fontSize: 14, color: Colors.black),
                      ),
                      Text(
                        'DT ${_priceRange.end.toInt()}',
                        style: const TextStyle(fontSize: 14, color: Colors.black),
                      ),
                    ],
                  ),
                  SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      activeTrackColor: const Color(0xFFDB3022),
                      inactiveTrackColor: Colors.grey[300],
                      thumbColor: const Color(0xFFDB3022),
                      overlayColor: const Color(0xFFDB3022).withOpacity(0.2),
                      trackHeight: 4,
                    ),
                    child: RangeSlider(
                      values: _priceRange,
                      min: _minPrice,
                      max: _maxPrice,
                      onChanged: (values) {
                        setState(() {
                          _priceRange = values;
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Colors
                  const Text(
                    'Colors',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: List.generate(_colors.length, (index) {
                      final isSelected = _selectedColorIndex == index;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedColorIndex = index;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 16),
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: _colors[index],
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? const Color(0xFFDB3022) : Colors.grey[300]!,
                              width: isSelected ? 2 : 1,
                            ),
                            boxShadow: _colors[index] == const Color(0xFFF6F6F6)
                                ? [BoxShadow(color: Colors.grey[300]!, blurRadius: 2)]
                                : null,
                          ),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),

                  // Sizes
                  const Text(
                    'Sizes',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: _sizes.map((size) {
                      final isSelected = _selectedSize == size;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedSize = size;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 12),
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFDB3022) : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? const Color(0xFFDB3022) : Colors.grey[300]!,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              size,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: isSelected ? Colors.white : Colors.black,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Category
                  const Text(
                    'Category',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.black,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((category) {
                      final isSelected = _selectedCategory == category;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _selectedCategory = category;
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFDB3022) : Colors.white,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isSelected ? const Color(0xFFDB3022) : Colors.grey[300]!,
                            ),
                          ),
                          child: Text(
                            category,
                            style: TextStyle(
                              fontSize: 14,
                              color: isSelected ? Colors.white : Colors.black,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Brand
                  InkWell(
                    onTap: () => _showBrandSelection(context),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Brand',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _selectedBrands.isEmpty ? 'Select brands' : _selectedBrands.join(', '),
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey[600],
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                        const Icon(Icons.chevron_right, color: Colors.grey),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),

          // Bottom Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      // Réinitialiser tous les filtres
                      setState(() {
                        _priceRange = RangeValues(_minPrice, _maxPrice);
                        _selectedColorIndex = -1;
                        _selectedSize = 'All';
                        _selectedCategory = 'All';
                        _selectedBrands = {};
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.black),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Discard',
                      style: TextStyle(color: Colors.black, fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context, {
                        'priceRange': _priceRange,
                        'color': _selectedColorIndex,
                        'size': _selectedSize,
                        'category': _selectedCategory,
                        'brands': _selectedBrands,
                      });
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDB3022),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Apply',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showBrandSelection(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => BrandSelectionSheet(
        brands: _brands,
        selectedBrands: _selectedBrands,
        onApply: (selected) {
          setState(() {
            _selectedBrands = selected;
          });
        },
      ),
    );
  }
}

// Brand Selection Sheet
class BrandSelectionSheet extends StatefulWidget {
  final List<String> brands;
  final Set<String> selectedBrands;
  final Function(Set<String>) onApply;

  const BrandSelectionSheet({
    Key? key,
    required this.brands,
    required this.selectedBrands,
    required this.onApply,
  }) : super(key: key);

  @override
  State<BrandSelectionSheet> createState() => _BrandSelectionSheetState();
}

class _BrandSelectionSheetState extends State<BrandSelectionSheet> {
  late Set<String> _selected;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _selected = Set.from(widget.selectedBrands);
  }

  @override
  Widget build(BuildContext context) {
    final filteredBrands = widget.brands
        .where((b) => b.toLowerCase().contains(_searchQuery.toLowerCase()))
        .toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(34)),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                // Back button and title
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Brand',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 16),
                // Search field
                TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: 'Search',
                    prefixIcon: const Icon(Icons.search, color: Colors.grey),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                ),
              ],
            ),
          ),

          // Brand list
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: filteredBrands.length,
              itemBuilder: (context, index) {
                final brand = filteredBrands[index];
                final isSelected = _selected.contains(brand);
                return InkWell(
                  onTap: () {
                    setState(() {
                      if (isSelected) {
                        _selected.remove(brand);
                      } else {
                        _selected.add(brand);
                      }
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          brand,
                          style: TextStyle(
                            fontSize: 16,
                            color: isSelected ? const Color(0xFFDB3022) : Colors.black,
                          ),
                        ),
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFDB3022) : Colors.transparent,
                            borderRadius: BorderRadius.circular(4),
                            border: Border.all(
                              color: isSelected ? const Color(0xFFDB3022) : Colors.grey[300]!,
                            ),
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 16)
                              : null,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Bottom Buttons
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.grey.withOpacity(0.1),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      setState(() {
                        _selected.clear();
                      });
                    },
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      side: const BorderSide(color: Colors.black),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Discard',
                      style: TextStyle(color: Colors.black, fontSize: 14),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      widget.onApply(_selected);
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFDB3022),
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(25),
                      ),
                    ),
                    child: const Text(
                      'Apply',
                      style: TextStyle(color: Colors.white, fontSize: 14),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
