import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/product_viewmodel.dart';

class AnalysisPage extends StatelessWidget {
  const AnalysisPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ViewModel'den güncel ürün listesini alıyoruz
    final viewModel = context.watch<ProductViewModel>();
    final products = viewModel.products;

    // --- ANALİZ HESAPLAMALARI ---
    final now = DateTime.now();

    // 1. Bozulmuş (SKT geçmiş)
    int expiredCount = products.where((p) => p.expiryDate.isBefore(now)).length;

    // 2. Kritik (ViewModel'deki mantığa göre: 3 gün veya daha az kalmış)
    int criticalCount = viewModel.criticalCount;

    // 3. Taze/Güvenli (Tarihi geçmemiş ve kritik olmayanlar)
    int healthyCount = products.length - expiredCount - criticalCount;

    return Scaffold(
      appBar: AppBar(title: const Text('Stok Analizi'), centerTitle: true),
      body: products.isEmpty
          ? const Center(
              child: Text(
                "Analiz edilecek ürün bulunamadı.\nLütfen önce ürün ekleyin.",
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Genel Durum Özeti",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),

                  // İSTATİSTİK KARTLARI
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

                  // LİSTE BAŞLIĞI
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Acil Tüketilmesi Gerekenler",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Icon(Icons.timer_outlined, color: Colors.orange),
                    ],
                  ),
                  const Divider(),

                  // SIRALANMIŞ ÜRÜN LİSTESİ (En yakın tarihliler üstte)
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length > 5 ? 5 : products.length,
                    itemBuilder: (context, index) {
                      // Ürünleri tarihe göre sırala
                      final sortedProducts = [...products];
                      sortedProducts.sort(
                        (a, b) => a.expiryDate.compareTo(b.expiryDate),
                      );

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
                            style: const TextStyle(fontSize: 16),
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

  // Özet Kart Tasarımı
  Widget _buildSummaryCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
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
