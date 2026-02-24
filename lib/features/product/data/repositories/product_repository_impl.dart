import '../../domain/models/product.dart';
import '../../domain/repositories/i_product_repository.dart';

class ProductRepositoryImpl implements IProductRepository {
  // Şimdilik verileri hafızada tutmak için geçici bir liste
  final List<Product> _tempDb = [];

  @override
  Future<List<Product>> getProducts() async {
    // Veritabanı işlemleri buraya gelecek
    return _tempDb;
  }

  @override
  Future<void> addProduct(Product product) async {
    _tempDb.add(product);
  }

  @override
  Future<void> deleteProduct(String id) async {
    _tempDb.removeWhere((p) => p.id == id);
  }

  @override
  Future<void> updateProduct(Product product) async {
    final index = _tempDb.indexWhere((p) => p.id == product.id);
    if (index != -1) {
      _tempDb[index] = product;
    }
  }
}
