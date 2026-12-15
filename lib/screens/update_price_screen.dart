
import 'package:flutter/material.dart';

import '../services/product_api.dart';

class UpdatePriceScreen extends StatefulWidget {
  final String token;

  const UpdatePriceScreen({
    super.key,
    required this.token,
  });

  @override
  State<UpdatePriceScreen> createState() => _UpdatePriceScreenState();
}

class _UpdatePriceScreenState extends State<UpdatePriceScreen> {
  final productIdController = TextEditingController();
  final priceController = TextEditingController();

  bool isLoading = false;
  String message = '';
  bool isSuccess = false;

  Future<void> updatePrice() async {
    final productId = productIdController.text.trim();
    final price = double.tryParse(
      priceController.text.trim().replaceAll(',', '.'),
    );

    if (productId.isEmpty ||
        int.tryParse(productId) == null ||
        int.parse(productId) < 1 ||
        price == null ||
        !price.isFinite ||
        price <= 0) {
      setState(() {
        message = 'Saisis un ID valide et un prix supérieur à zéro.';
        isSuccess = false;
      });
      return;
    }

    setState(() {
      isLoading = true;
      message = '';
    });

    try {
      final updatedRows = await ProductApi.updateProductPrice(
        productId: productId,
        price: price,
        token: widget.token,
      );

      if (!mounted) return;

      setState(() {
        isSuccess = updatedRows > 0;
        message = updatedRows > 0
            ? 'Prix modifié avec succès.'
            : 'Aucun produit n’a été modifié.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSuccess = false;
        message = 'Erreur : $e';
      });
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    productIdController.dispose();
    priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le prix'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Mise à jour du prix d’un produit',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: productIdController,
              keyboardType: TextInputType.number,
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              autofillHints: null,
              decoration: const InputDecoration(
                labelText: 'ID du produit',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              autocorrect: false,
              enableSuggestions: false,
              enableIMEPersonalizedLearning: false,
              autofillHints: null,
              decoration: const InputDecoration(
                labelText: 'Nouveau prix (DA)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: isLoading ? null : updatePrice,
              child: isLoading
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Mettre à jour'),
            ),
            const SizedBox(height: 16),
            if (message.isNotEmpty)
              Text(
                message,
                style: TextStyle(
                  fontSize: 16,
                  color: isSuccess ? Colors.green : Colors.red,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

