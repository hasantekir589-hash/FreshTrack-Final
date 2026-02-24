class Product {
  final String id;
  final String name;
  final DateTime expiryDate;
  final int stock;
  final String category;
  final DateTime createdAt;

  Product({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.stock,
    required this.category,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  int get quantity => stock;

  double get remainingPercentage {
    final totalDays = expiryDate.difference(createdAt).inDays;
    final remainingDays = expiryDate.difference(DateTime.now()).inDays;
    if (totalDays <= 0) return 0.0;
    return (remainingDays / totalDays).clamp(0.0, 1.0);
  }

  bool get isCritical => remainingPercentage < 0.3;
  bool get isExpired => expiryDate.isBefore(DateTime.now());

  // --- HAFIZA İÇİN YENİ EKLENEN KISIMLAR ---

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'expiryDate': expiryDate.toIso8601String(),
      'stock': stock,
      'category': category,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      expiryDate: DateTime.parse(json['expiryDate']),
      stock: json['stock'],
      category: json['category'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
