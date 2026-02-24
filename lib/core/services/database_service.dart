import 'package:flutter/material.dart';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../../../features/product/data/models/product_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;
  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('freshtrack_final.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE products(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            expiryDate TEXT NOT NULL,
            stock REAL NOT NULL,
            category TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insert(ProductModel product) async {
    try {
      final db = await instance.database;
      // toMap() fonksiyonunun çıktısını kontrol ederek ekliyoruz
      final data = product.toMap();
      debugPrint("216 Log: Gönderilen Veri: $data");
      final id = await db.insert('products', data);
      return id;
    } catch (e) {
      debugPrint("216 Log: INSERT HATASI: $e");
      rethrow;
    }
  }

  Future<List<ProductModel>> getAll() async {
    final db = await instance.database;
    final List<Map<String, dynamic>> maps = await db.query('products');
    return maps.map((json) => ProductModel.fromMap(json)).toList();
  }

  Future<int> update(ProductModel product) async {
    final db = await instance.database;
    return await db.update(
      'products',
      product.toMap(),
      where: 'name = ?',
      whereArgs: [product.name],
    );
  }

  Future<int> delete(String name) async {
    final db = await instance.database;
    return await db.delete('products', where: 'name = ?', whereArgs: [name]);
  }
}
