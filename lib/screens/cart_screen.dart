
import 'package:flutter/material.dart';

import '../database/database_helper.dart';
import '../services/app_preferences.dart';
import 'notification_page.dart';
import 'privacy_page.dart';
import 'storage_page.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  late Future<List<Map<String, dynamic>>> cartFuture;

  @override
  void initState() {
    super.initState();
    cartFuture = DatabaseHelper.instance.getCart();
  }

  Future<void> refreshCart() async {
    final future = DatabaseHelper.instance.getCart();
    setState(() {
      cartFuture = future;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mon panier')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: cartFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Text('Erreur : ${snapshot.error}'),
            );
          }

          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return const Center(
              child: Text('Ton panier est vide.'),
            );
          }

          double total = 0;

          for (final item in items) {
            total += (item['price'] as num).toDouble() *
                (item['quantity'] as num).toInt();
          }

          return Column(
            children: [
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];
                    final price = (item['price'] as num).toDouble();
                    final quantity =
                        (item['quantity'] as num).toInt();
                    final productId =
                        (item['id'] as num).toInt();

                    return ListTile(
                      leading: const Icon(
                        Icons.shopping_bag_outlined,
                      ),
                      title: Text(item['name'].toString()),
                      subtitle: Text(
                        '$quantity × ${price.toStringAsFixed(0)} DA',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        onPressed: () async {
                          await DatabaseHelper.instance
                              .removeFromCart(productId);

                          if (!mounted) return;
                          await refreshCart();
                        },
                      ),
                    );
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Total : ${total.toStringAsFixed(0)} DA',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const StoragePage(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.local_shipping_outlined),
                          label: Text(
                            AppPreferences.instance.text(
                              'Adresse de livraison',
                              'Delivery address',
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const PrivacyPage(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.visibility_off_outlined),
                          label: Text(
                            AppPreferences.instance.text(
                              'Vue privée',
                              'Private view',
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const NotificationPage(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.notifications_outlined),
                          label: Text(
                            AppPreferences.instance.text(
                              'Notifications commande',
                              'Order alerts',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}