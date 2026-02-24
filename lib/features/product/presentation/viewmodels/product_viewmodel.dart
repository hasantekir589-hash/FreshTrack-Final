import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/models/product.dart';

class ProductViewModel extends ChangeNotifier {
  List<Product> _products = [];
  List<Product> get products => _products;

  bool _isDarkMode = false;
  bool get isDarkMode => _isDarkMode;

  // Analiz ve Dashboard için gerekli hesaplamalar
  int get criticalCount => _products.where((p) => p.isCritical).length;
  int get safeCount =>
      _products.where((p) => !p.isCritical && !p.isExpired).length;

  ProductViewModel() {
    loadFromDisk();
  }

  // TEMA DEĞİŞTİRME
  void toggleTheme() {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
  }

  // ÜRÜN EKLEME
  Future<void> addProduct(String name, DateTime expiry, int qty) async {
    final newProduct = Product(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      expiryDate: expiry,
      stock: qty,
      category: 'Genel',
    );
    _products.add(newProduct);
    notifyListeners();
    await saveToDisk();
  }

  // --- YENİ EKLENEN: STOK GÜNCELLEME (Dashboard Butonları İçin) ---
  Future<void> updateProductStock(String id, int newStock) async {
    final index = _products.indexWhere((p) => p.id == id);
    if (index != -1 && newStock >= 0) {
      // Mevcut ürünü alıp sadece stoğunu değiştirerek listeyi güncelliyoruz
      final oldProduct = _products[index];
      _products[index] = Product(
        id: oldProduct.id,
        name: oldProduct.name,
        expiryDate: oldProduct.expiryDate,
        stock: newStock,
        category: oldProduct.category,
      );
      notifyListeners();
      await saveToDisk();
    }
  }

  // ÜRÜN GÜNCELLEME (Edit sayfası için genel fonksiyon)
  Future<void> updateProduct(Product product) async {
    final index = _products.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _products[index] = product;
      notifyListeners();
      await saveToDisk();
    }
  }

  // ÜRÜN SİLME
  Future<void> deleteProduct(String id) async {
    _products.removeWhere((p) => p.id == id);
    notifyListeners();
    await saveToDisk();
  }

  // BARKODDAN ÜRÜN ADI GETİRME
  Future<String> fetchProductName(String barcode) async {
    return 'Ürün $barcode';
  }

  // HAFIZAYA KAYDET
  Future<void> saveToDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encodedData = json.encode(
        _products.map((p) => p.toJson()).toList(),
      );
      await prefs.setString('user_products', encodedData);
      debugPrint("--- VERİ DİSKE YAZILDI: ${_products.length} ÜRÜN ---");
    } catch (e) {
      debugPrint("Kayıt Hatası: $e");
    }
  }

  // HAFIZADAN YÜKLE
  Future<void> loadFromDisk() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? encodedData = prefs.getString('user_products');

      if (encodedData != null) {
        final List<dynamic> decodedData = json.decode(encodedData);
        _products = decodedData.map((item) => Product.fromJson(item)).toList();
        notifyListeners();
        debugPrint("--- VERİLER DİSKTEN OKUNDU: ${_products.length} ÜRÜN ---");
      }
    } catch (e) {
      debugPrint("Yükleme Hatası: $e");
    }
  }
}
