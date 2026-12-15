
class Product {
  final int? id;
  final String name;
  final String description;
  final double price;
  final String category;
  final String imageUrl;
  final int stock;

  const Product({
    this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.category,
    this.imageUrl = '',
    this.stock = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'category': category,
      'imageUrl': imageUrl,
      'stock': stock,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'] as int?,
      name: map['name'] as String,
      description: map['description'] as String,
      price: (map['price'] as num).toDouble(),
      category: map['category'] as String,
      imageUrl: map['imageUrl'] as String? ?? '',
      stock: (map['stock'] as num?)?.toInt() ?? 0,
    );
  }
}