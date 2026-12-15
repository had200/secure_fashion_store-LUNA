
import 'dart:async';
import 'package:flutter/material.dart';

import '../services/app_preferences.dart';
import '../services/auth_service.dart';
import '../services/product_api.dart';
import '../models/product.dart';
import 'login_screen.dart';
import 'cart_screen.dart';
import 'notification_page.dart';
import 'privacy_page.dart';
import 'storage_page.dart';
import 'update_price_screen.dart';
import 'product_details_screen.dart';

class HomeScreen extends StatefulWidget {
  final Map<String, dynamic>? currentUser;

  const HomeScreen({super.key, this.currentUser});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<Product>> productsFuture;
  late Future<Map<String, dynamic>?> userFuture;
  Timer? _sessionTimer;
  late final AppLifecycleListener _lifecycleListener;

  final TextEditingController searchController =
      TextEditingController();

  String selectedCategory = 'Tout';
  String searchText = '';
  bool _obscureSearch = false;

  @override
  void initState() {
    super.initState();
    productsFuture = ProductApi.searchProducts();
    _startTimerIfNeeded(widget.currentUser);
    userFuture = _initSession();
    _lifecycleListener = AppLifecycleListener(
      onStateChange: (state) {
        if (state != AppLifecycleState.resumed && !_obscureSearch) {
          setState(() => _obscureSearch = true);
        }
      },
    );
  }

  void _startTimerIfNeeded(Map<String, dynamic>? user) {
    if (user != null && user['role'] != 'admin') {
      _sessionTimer?.cancel();
      _sessionTimer = Timer(const Duration(seconds: 10), () {
        _handleSessionExpired();
      });
    }
  }

  Future<Map<String, dynamic>?> _initSession() async {
    final user = await AuthService.validateSession();
    if (user != null) {
      _startTimerIfNeeded(user);
    }
    return user;
  }

  void _handleSessionExpired() async {
    _sessionTimer?.cancel();
    try {
      await AuthService.logout();
    } catch (_) {}

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Session expirée (10s). Reconnecte-toi.'),
        backgroundColor: Colors.redAccent,
        duration: Duration(seconds: 3),
      ),
    );

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    _sessionTimer?.cancel();
    searchController.dispose();
    super.dispose();
  }

  Future<void> _saveCurrentSearch() async {
    final query = searchController.text.trim();
    if (query.isEmpty) return;
    await AppPreferences.instance.saveSearch(query);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppPreferences.instance.text(
            'Recherche enregistrée dans le stockage sécurisé.',
            'Search saved in secure storage.',
          ),
        ),
      ),
    );
  }

  Future<void> _loadSavedSearch() async {
    final saved = await AppPreferences.instance.readSavedSearch();
    if (!mounted) return;
    if (saved == null || saved.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppPreferences.instance.text(
              'Aucune recherche enregistrée.',
              'No saved search.',
            ),
          ),
        ),
      );
      return;
    }
    searchController.text = saved;
    searchProducts(saved);
  }

  Future<void> _deleteSavedSearch() async {
    await AppPreferences.instance.deleteSavedSearch();
    if (!mounted) return;
    searchController.clear();
    searchProducts('');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppPreferences.instance.text(
            'Recherche enregistrée supprimée.',
            'Saved search deleted.',
          ),
        ),
      ),
    );
  }

  void searchProducts(String value) {
    setState(() {
      searchText = value;
    });
  }

  Future<void> _openUpdatePriceScreen() async {
    try {
      final token = await AuthService.getToken();

      if (!mounted) return;

      if (token == null || token.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Session expirée. Reconnecte-toi.',
            ),
          ),
        );
        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => UpdatePriceScreen(token: token),
        ),
      );

      if (!mounted) return;

      setState(() {
        productsFuture = ProductApi.searchProducts();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Impossible d’ouvrir la modification : $e'),
        ),
      );
    }
  }

  Future<void> _logout() async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text(
          'Voulez-vous vraiment vous déconnecter de votre compte ?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );

    if (shouldLogout != true || !mounted) return;

    try {
      await AuthService.logout();

      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(),
        ),
        (route) => false,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Déconnexion impossible. Réessaie.',
          ),
        ),
      );
    }
  }

  void _reloadProducts() {
    setState(() {
      productsFuture = ProductApi.searchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    final config = AppPreferences.instance;

    return ListenableBuilder(
      listenable: config,
      builder: (context, _) {
        return FutureBuilder<Map<String, dynamic>?>(
          future: userFuture,
          builder: (context, userSnapshot) {
            final user = userSnapshot.data;
            final isAdmin =
                user != null && user['role'] == 'admin';

            final accent = Theme.of(context).colorScheme.primary;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'LUNA',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            actions: [
              if (userSnapshot.connectionState ==
                      ConnectionState.done &&
                  isAdmin)
                IconButton(
                  tooltip: config.text('Modifier les prix', 'Update prices'),
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: _openUpdatePriceScreen,
                ),
              IconButton(
                tooltip: config.text('Stockage & Préférences', 'Storage & Preferences'),
                icon: const Icon(Icons.tune_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const StoragePage(),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: config.text('Confidentialité & Aperçu', 'Private View'),
                icon: const Icon(Icons.shield_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const PrivacyPage(),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: config.text('Notifications', 'Notifications'),
                icon: const Icon(Icons.notifications_outlined),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationPage(),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: config.text('Panier', 'Cart'),
                icon: const Icon(
                  Icons.shopping_bag_outlined,
                ),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CartScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                tooltip: config.text('Se déconnecter', 'Logout'),
                icon: const Icon(Icons.logout),
                onPressed: _logout,
              ),
            ],
          ),
          body: FutureBuilder<List<Product>>(
            future: productsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(),
                );
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Impossible de charger les produits.',
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        FilledButton.icon(
                          onPressed: _reloadProducts,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Réessayer'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              final products = snapshot.data ?? [];

              final categories = <String>{
                'Tout',
                ...products.map(
                  (product) => product.category,
                ),
              }.toList();

              final filteredProducts = products.where((product) {
                final matchesCategory =
                    selectedCategory == 'Tout' ||
                    product.category == selectedCategory;

                final matchesSearch = product.name
                    .toLowerCase()
                    .contains(searchText.toLowerCase());

                return matchesCategory && matchesSearch;
              }).toList();

              return RefreshIndicator(
                onRefresh: () async {
                  final future = ProductApi.searchProducts();

                  setState(() {
                    productsFuture = future;
                  });

                  await future;
                },
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    const SizedBox(height: 8),
                    const Text(
                      'TON STYLE, TA SIGNATURE.',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      config.text(
                        'Découvre notre collection',
                        'Discover our collection',
                      ),
                      style: TextStyle(
                        fontSize: 15,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: searchController,
                      obscureText: _obscureSearch,
                      autocorrect: false,
                      enableSuggestions: false,
                      enableIMEPersonalizedLearning: false,
                      autofillHints: null,
                      onChanged: searchProducts,
                      decoration: InputDecoration(
                        hintText: config.text(
                          'Rechercher un produit...',
                          'Search for a product...',
                        ),
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              tooltip: _obscureSearch
                                  ? config.text('Afficher la recherche', 'Show search')
                                  : config.text('Masquer la recherche', 'Hide search'),
                              icon: Icon(
                                _obscureSearch
                                    ? Icons.visibility_outlined
                                    : Icons.visibility_off_outlined,
                              ),
                              onPressed: () {
                                setState(() {
                                  _obscureSearch = !_obscureSearch;
                                });
                              },
                            ),
                            if (searchText.isNotEmpty)
                              IconButton(
                                icon: const Icon(Icons.clear),
                                onPressed: () {
                                  searchController.clear();
                                  searchProducts('');
                                },
                              ),
                          ],
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton.icon(
                          onPressed: _saveCurrentSearch,
                          icon: const Icon(Icons.bookmark_add_outlined, size: 18),
                          label: Text(config.text('Sauver recherche', 'Save search')),
                        ),
                        TextButton.icon(
                          onPressed: _loadSavedSearch,
                          icon: const Icon(Icons.bookmark_outline, size: 18),
                          label: Text(config.text('Charger', 'Load')),
                        ),
                        TextButton.icon(
                          onPressed: _deleteSavedSearch,
                          icon: const Icon(Icons.delete_outline, size: 18),
                          label: Text(config.text('Supprimer', 'Delete')),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      config.text('Catégories', 'Categories'),
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: categories.map((category) {
                          return Padding(
                            padding: const EdgeInsets.only(
                              right: 8,
                            ),
                            child: ChoiceChip(
                              label: Text(category),
                              selected:
                                  selectedCategory == category,
                              onSelected: (_) {
                                setState(() {
                                  selectedCategory = category;
                                });
                              },
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment:
                          MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Nos produits',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${filteredProducts.length} produit(s)',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    if (filteredProducts.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(
                          vertical: 40,
                        ),
                        child: Center(
                          child: Text('Aucun produit trouvé.'),
                        ),
                      )
                    else
                      GridView.builder(
                        shrinkWrap: true,
                        physics:
                            const NeverScrollableScrollPhysics(),
                        itemCount: filteredProducts.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.72,
                        ),
                        itemBuilder: (context, index) {
                          final product =
                              filteredProducts[index];

                          return Card(
                            clipBehavior: Clip.antiAlias,
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius:
                                  BorderRadius.circular(16),
                            ),
                            child: InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ProductDetailsScreen(
                                      product: product,
                                    ),
                                  ),
                                );
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Expanded(
                                      child: Center(
                                        child: Icon(
                                          Icons.checkroom_outlined,
                                          size: 64,
                                          color: accent.withValues(alpha: 0.65),
                                        ),
                                      ),
                                    ),
                                    Text(
                                      product.name,
                                      maxLines: 2,
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      '${product.price} DA',
                                      style: TextStyle(
                                        color: accent,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      product.category,
                                      maxLines: 1,
                                      overflow:
                                          TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: Colors.grey.shade600,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                  ],
                ),
              );
            },
          ),
        );
          },
        );
      },
    );
  }
}

