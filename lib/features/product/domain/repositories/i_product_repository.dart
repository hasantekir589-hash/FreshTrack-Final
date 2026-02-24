import '../models/product.dart'; // Silinen entities yerine models klasörüne bağladık

abstract class IProductRepository {
  // Tüm ürünleri getir
  Future<List<Product>> getProducts();

  // Yeni ürün ekle
  Future<void> addProduct(Product product);

  // Ürünü sil
  Future<void> deleteProduct(String id);

  // Ürünü güncelle (Edit sayfasındaki hata için gerekli)
  Future<void> updateProduct(Product product);
}
