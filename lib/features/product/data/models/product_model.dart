class ProductModel {
  final int? id;
  final String name;
  final String category;
  final DateTime expiryDate;
  final int stock;

  ProductModel({
    this.id,
    required this.name,
    required this.category,
    required this.expiryDate,
    required this.stock,
  });

  ProductModel copyWith({
    int? id,
    String? name,
    String? category,
    DateTime? expiryDate,
    int? stock,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      expiryDate: expiryDate ?? this.expiryDate,
      stock: stock ?? this.stock,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'expiryDate': expiryDate.toIso8601String(),
      'stock': stock,
    };
  }

  factory ProductModel.fromMap(Map<String, dynamic> map) {
    return ProductModel(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      expiryDate: DateTime.parse(map['expiryDate'] as String),
      stock: map['stock'] as int,
    );
  }
}
