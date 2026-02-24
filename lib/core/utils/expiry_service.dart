import 'package:flutter/material.dart';

class ExpiryService {
  static int remainingDays(DateTime expiryDate) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final expiry = DateTime(expiryDate.year, expiryDate.month, expiryDate.day);
    return expiry.difference(today).inDays;
  }

  static String getRemainingText(DateTime expiryDate) {
    final days = remainingDays(expiryDate);
    if (days < 0) return "SKT Geçti (${days.abs()} gün)";
    if (days == 0) return "Bugün Son Gün!";
    return "$days gün kaldı";
  }

  static Color getColor(DateTime expiryDate) {
    final days = remainingDays(expiryDate);
    if (days < 0) return Colors.red;
    if (days <= 3) return Colors.orange;
    return Colors.green;
  }
}
