import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:freshtrack/features/product/data/models/product_model.dart';
import 'package:freshtrack/features/product/presentation/viewmodels/product_viewmodel.dart';

class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProductViewModel>();
    final products = viewModel.products;

    final now = DateTime.now();

    final expiredCount = products
        .where((p) => p.expiryDate.isBefore(now))
        .length;

    final criticalCount = viewModel.criticalCount;

    final healthyCount = products.where((p) {
      final daysLeft = p.expiryDate.difference(now).inDays;
      return daysLeft > 3;
    }).length;

    final sortedProducts = [...products];
    sortedProducts.sort((a, b) => a.expiryDate.compareTo(b.expiryDate));

    return Scaffold(
      appBar: AppBar(title: const Text('Stok Analizi'), centerTitle: true),
      body: products.isEmpty
          ? const Center(
              child: Text(
                "Analiz edilecek ürün bulunamadı.\nLütfen önce ürün ekleyin.",
                textAlign: TextAlign.center,
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Genel Durum Özeti",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      _buildSummaryCard(
                        "Bozulmuş",
                        expiredCount.toString(),
                        Colors.grey,
                      ),
                      const SizedBox(width: 8),
                      _buildSummaryCard(
                        "Kritik",
                        criticalCount.toString(),
                        Colors.redAccent,
                      ),
                      const SizedBox(width: 8),
                      _buildSummaryCard(
                        "Güvenli",
                        healthyCount.toString(),
                        Colors.green,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "Acil Tüketilmesi Gerekenler",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Icon(Icons.timer_outlined, color: Colors.orange),
                    ],
                  ),
                  const Divider(),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: sortedProducts.length > 5
                        ? 5
                        : sortedProducts.length,
                    itemBuilder: (context, index) {
                      final product = sortedProducts[index];
                      final daysLeft = product.expiryDate
                          .difference(now)
                          .inDays;

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: daysLeft < 0
                                ? Colors.black
                                : (daysLeft <= 3 ? Colors.red : Colors.green),
                            child: const Icon(
                              Icons.shopping_basket,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                          title: Text(
                            product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            daysLeft < 0
                                ? "Tarihi geçmiş!"
                                : "Kalan süre: $daysLeft gün",
                          ),
                          trailing: Text(
                            "${product.stock} Adet",
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildSummaryCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: Colors.green.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
