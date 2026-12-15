import 'dart:convert';
import '../models/product.dart';
import 'api_client.dart';

class ProductApi {
  // ── Appelé par home_screen.dart ────────────────────────────────
  static Future<List<Product>> searchProducts() async {
    final client = await createApiClient();
    final resp = await client.get(Uri.parse('$apiBaseUrl/secure/search'));
    if (resp.statusCode != 200) {
      throw Exception('Chargement des produits impossible');
    }
    final List<dynamic> raw = jsonDecode(resp.body) as List<dynamic>;
    return raw.map(_productFromJson).toList();
  }

  // ── Appelé par update_price_screen.dart ────────────────────────
  static Future<int> updateProductPrice({
    required String productId,
    required double price,
    required String token,
  }) async {
    final client = await createApiClient();
    final resp = await client.put(
      Uri.parse('$apiBaseUrl/secure/update-price'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $token',
      },
      body: jsonEncode({
        'product_id': int.parse(productId),
        'price': price,
      }),
    );
    if (resp.statusCode != 200) {
      throw Exception('Mise à jour impossible (${resp.statusCode})');
    }
    final data = jsonDecode(resp.body) as Map<String, dynamic>;
    return (data['updated_rows'] as num).toInt();
  }

  // ── Mappe le JSON de l'API vers Product ────────────────────────
  static Product _productFromJson(dynamic json) {
    final map = json as Map<String, dynamic>;
    return Product(
      id: (map['id'] as num?)?.toInt(),
      name: map['name']?.toString() ?? '',
      price: (map['price'] as num?)?.toDouble() ?? 0,
      category: map['category']?.toString() ?? 'Tout',
      description: map['description']?.toString() ?? '',
      stock: (map['stock'] as num?)?.toInt() ?? 999,
    );
  }
}