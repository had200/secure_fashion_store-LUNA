
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/product.dart';

class DatabaseHelper {
  DatabaseHelper._();

  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    final dbPath = await getDatabasesPath();

    _database = await openDatabase(
      join(dbPath, 'fashion_store.db'),
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE products (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            description TEXT NOT NULL,
            price REAL NOT NULL,
            category TEXT NOT NULL,
            imageUrl TEXT NOT NULL DEFAULT '',
            stock INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE cart (
            productId INTEGER PRIMARY KEY,
            quantity INTEGER NOT NULL DEFAULT 1,
            FOREIGN KEY (productId) REFERENCES products(id)
          )
        ''');

        final products = [
          {
            'name': 'T-shirt Essential',
            'description': 'T-shirt confortable pour tous les jours.',
            'price': 1800.0,
            'category': 'Vêtements',
            'imageUrl': '',
            'stock': 20,
          },
          {
            'name': 'Veste Casual',
            'description': 'Veste moderne et décontractée.',
            'price': 5500.0,
            'category': 'Vêtements',
            'imageUrl': '',
            'stock': 12,
          },
          {
            'name': 'Sneakers Urban',
            'description': 'Chaussures pour un look urbain.',
            'price': 6200.0,
            'category': 'Chaussures',
            'imageUrl': '',
            'stock': 8,
          },
          {
            'name': 'Sac Minimal',
            'description': 'Sac pratique au design minimaliste.',
            'price': 3200.0,
            'category': 'Accessoires',
            'imageUrl': '',
            'stock': 15,
          },
        ];

        for (final product in products) {
          await db.insert('products', product);
        }
      },
    );

    return _database!;
  }

  Future<List<Product>> getProducts() async {
    final db = await database;
    final rows = await db.query('products', orderBy: 'id DESC');

    return rows.map(Product.fromMap).toList();
  }

  Future<void> addToCart(int productId) async {
    final db = await database;

    await db.rawInsert('''
      INSERT INTO cart (productId, quantity)
      VALUES (?, 1)
      ON CONFLICT(productId)
      DO UPDATE SET quantity = quantity + 1
    ''', [productId]);
  }

  Future<List<Map<String, dynamic>>> getCart() async {
    final db = await database;

    return db.rawQuery('''
      SELECT products.*, cart.quantity
      FROM cart
      INNER JOIN products ON products.id = cart.productId
      ORDER BY products.name
    ''');
  }

  Future<void> removeFromCart(int productId) async {
    final db = await database;

    await db.delete(
      'cart',
      where: 'productId = ?',
      whereArgs: [productId],
    );
  }
}