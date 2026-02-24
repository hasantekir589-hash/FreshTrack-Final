class Product {
  final String id;
  final String name;
  final DateTime expiryDate;
  final DateTime addedDate;
  final int quantity;

  Product({
    required this.id,
    required this.name,
    required this.expiryDate,
    required this.addedDate,
    this.quantity = 1,
  });

  double get remainingPercentage {
    final now = DateTime.now();
    final totalDays = expiryDate.difference(addedDate).inDays;
    final remainingDays = expiryDate.difference(now).inDays;
    if (totalDays <= 0) return 0.0;
    double percent = remainingDays / totalDays;
    return percent.clamp(0.0, 1.0);
  }
}
