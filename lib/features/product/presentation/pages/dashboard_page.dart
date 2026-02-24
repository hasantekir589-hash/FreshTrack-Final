import 'package:flutter/material.dart';
import 'package:freshtrack/features/product/data/models/product_model.dart';
import 'package:provider/provider.dart';

// Klasör yapına göre garantilenmiş relative importlar
import '../viewmodels/product_viewmodel.dart';
import 'add_product_page.dart';
import 'barcode_scanner_page.dart';
import 'receipt_scanner_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProductViewModel>();

    // Gruplandırma mantığında ProductModel kullanıldı
    Map<String, List<ProductModel>> groupedProducts = {};
    for (var p in viewModel.products) {
      groupedProducts.putIfAbsent(p.category, () => []).add(p);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('FreshTrack Dashboard'),
        actions: [
          IconButton(
            icon: Icon(
              viewModel.isDarkMode ? Icons.light_mode : Icons.dark_mode,
            ),
            onPressed: () => viewModel.toggleTheme(),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                _buildStatusCard(
                  'Kritik / Geçmiş',
                  viewModel.criticalCount.toString(),
                  Colors.redAccent,
                ),
                const SizedBox(width: 16),
                _buildStatusCard(
                  'Güvenli',
                  viewModel.safeCount.toString(),
                  Colors.greenAccent,
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Envanterim',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            viewModel.products.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Text('Henüz ürün yok.'),
                    ),
                  )
                : Column(
                    children: groupedProducts.entries.map((entry) {
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8.0),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.folder_open,
                                  size: 18,
                                  color: Colors.blueGrey,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  entry.key.toUpperCase(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blueGrey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ...entry.value
                              .map(
                                (product) => _buildProductCard(
                                  product,
                                  viewModel,
                                  context,
                                ),
                              )
                              .toList(),
                          const Divider(height: 32),
                        ],
                      );
                    }).toList(),
                  ),
          ],
        ),
      ),
      floatingActionButton: _buildFabMenu(context),
    );
  }

  Widget _buildProductCard(
    ProductModel product,
    ProductViewModel viewModel,
    BuildContext context,
  ) {
    final remainingDays = product.expiryDate.difference(DateTime.now()).inDays;
    Color statusColor = remainingDays < 0
        ? Colors.red
        : (remainingDays <= 3 ? Colors.orange : Colors.green);

    return Dismissible(
      key: Key(
        product.id?.toString() ?? product.name + product.expiryDate.toString(),
      ),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) {
        if (product.id != null) {
          viewModel.deleteProduct(product.id!);
        }
      },
      child: Card(
        margin: const EdgeInsets.only(bottom: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: ListTile(
          leading: CircleAvatar(
            // withValues kullanımı (Lint uyarılarını çözer)
            backgroundColor: statusColor.withValues(alpha: 0.1),
            child: Icon(Icons.inventory_2, color: statusColor),
          ),
          title: Text(
            product.name,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          subtitle: Text(
            remainingDays < 0 ? 'Tarihi Geçti!' : 'Kalan Gün: $remainingDays',
            style: TextStyle(
              color: statusColor,
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
          trailing: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              IconButton(
                icon: const Icon(
                  Icons.remove_circle_outline,
                  color: Colors.orange,
                ),
                onPressed: product.stock > 0 && product.id != null
                    ? () => viewModel.updateProductStock(
                        product.id!,
                        product.stock - 1,
                      )
                    : null,
              ),
              Text(
                '${product.stock.toInt()}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: Colors.green),
                onPressed: product.id != null
                    ? () => viewModel.updateProductStock(
                        product.id!,
                        product.stock + 1,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusCard(String title, String count, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withValues(alpha: 0.5)),
        ),
        child: Column(
          children: [
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
            Text(
              count,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFabMenu(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FloatingActionButton.small(
          heroTag: "receipt_btn",
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const ReceiptScannerPage()),
          ),
          backgroundColor: Colors.orangeAccent,
          child: const Icon(Icons.receipt_long, color: Colors.white),
        ),
        const SizedBox(height: 12),
        FloatingActionButton.small(
          heroTag: "barcode_btn",
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const BarcodeScannerPage()),
          ),
          backgroundColor: Colors.blueAccent,
          child: const Icon(Icons.qr_code_scanner, color: Colors.white),
        ),
        const SizedBox(height: 12),
        FloatingActionButton(
          heroTag: "add_btn",
          onPressed: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (c) => const AddProductPage()),
          ),
          backgroundColor: Colors.green,
          child: const Icon(Icons.add, size: 30, color: Colors.white),
        ),
      ],
    );
  }
}
