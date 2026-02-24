class ProductModel {
  final int? id;
  final String name;
  final DateTime expiryDate;
  final double stock;
  final String category;

  ProductModel({
    this.id,
    required this.name,
    required this.expiryDate,
    required this.stock,
    required this.category,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "name": name,
      "expiryDate": expiryDate.toIso8601String(),
      "stock": stock,
      "category": category,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map["id"],
      name: map["name"],
      expiryDate: DateTime.parse(map["expiryDate"]),
      stock: (map["stock"] as num).toDouble(),
      category: map["category"],
    );
  }
}
