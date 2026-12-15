
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../database/database_helper.dart';
import '../models/product.dart';
import '../services/app_preferences.dart';

class ProductDetailsScreen extends StatelessWidget {
  final Product product;

  const ProductDetailsScreen({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails du produit'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Expanded(
              child: Center(
                child: Icon(
                  Icons.checkroom,
                  size: 140,
                  color: Color(0xFF8D5A63),
                ),
              ),
            ),
            Text(
              product.category,
              style: const TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 8),
            Text(
              product.name,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Text(product.description),
            const SizedBox(height: 12),
            Text(
              '${product.price.toStringAsFixed(0)} DA',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Color(0xFF8D5A63),
              ),
            ),
            const SizedBox(height: 12),
            Text('Stock : ${product.stock}'),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () async {
                final code = 'P-${product.id ?? '001'}';
                await Clipboard.setData(ClipboardData(text: code));
                if (!context.mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      AppPreferences.instance.text(
                        'Code produit public $code copié.',
                        'Public product code $code copied.',
                      ),
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.copy_outlined),
              label: Text(
                AppPreferences.instance.text(
                  'Copier le code produit (P-${product.id ?? '001'})',
                  'Copy product code (P-${product.id ?? '001'})',
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: product.id == null || product.stock <= 0
                    ? null
                    : () async {
                        await DatabaseHelper.instance.addToCart(
                          product.id!,
                        );

                        if (!context.mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Produit ajouté au panier'),
                          ),
                        );
                      },
                icon: const Icon(Icons.shopping_bag_outlined),
                label: const Text('Ajouter au panier'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}