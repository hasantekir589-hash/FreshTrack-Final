import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:freshtrack/features/product/data/models/product_model.dart';

class ProductViewModel extends ChangeNotifier {
  List<ProductModel> _products = [];
  List<ProductModel> get products => _products;

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  int get criticalCount {
    final now = DateTime.now();
    return _products.where((p) {
      final daysLeft = p.expiryDate.difference(now).inDays;
      return daysLeft >= 0 && daysLeft <= 3;
    }).length;
  }

  int get safeCount {
    final now = DateTime.now();
    return _products.where((p) {
      final daysLeft = p.expiryDate.difference(now).inDays;
      return daysLeft > 3;
    }).length;
  }

  ProductViewModel() {
    loadFromDisk();
  }

  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  Future<String?> fetchProductName(String barcode) async {
    return "Barkodlu Ürün ($barcode)";
  }

  Future<void> updateProduct(ProductModel product) async {
    final index = _products.indexWhere(
      (p) => p.id != null && p.id == product.id,
    );

    if (index != -1) {
      _products[index] = product;
      notifyListeners();
      await saveToDisk();
    }
  }

  Future<void> addProduct(ProductModel product) async {
    final newId = _products.isEmpty
        ? 1
        : (_products.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);

    _products.add(product.copyWith(id: newId));
    notifyListeners();
    await saveToDisk();
  }

  Future<void> updateProductStock(int id, int newStock) async {
    final index = _products.indexWhere((p) => p.id == id);

    if (index != -1 && newStock >= 0) {
      _products[index] = _products[index].copyWith(stock: newStock);
      notifyListeners();
      await saveToDisk();
    }
  }

  Future<void> deleteProduct(int id) async {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
    await saveToDisk();
  }

  Future<void> saveToDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedData = json.encode(_products.map((p) => p.toMap()).toList());
      await prefs.setString('user_products', encodedData);
    } catch (e) {
      debugPrint("Kayıt Hatası: $e");
    }
  }

  Future<void> loadFromDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final encodedData = prefs.getString('user_products');

      if (encodedData != null) {
        final List<dynamic> decodedData = json.decode(encodedData);

        _products = decodedData
            .map((item) => ProductModel.fromMap(item))
            .toList();

        notifyListeners();
      }
    } catch (e) {
      debugPrint("Yükleme Hatası: $e");
    }
  }
}
