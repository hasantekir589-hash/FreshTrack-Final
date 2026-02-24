import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:freshtrack/features/product/presentation/viewmodels/product_viewmodel.dart';
import 'package:freshtrack/features/product/presentation/pages/add_product_page.dart';
import 'package:freshtrack/features/product/presentation/pages/barcode_scanner_page.dart';
import 'package:freshtrack/features/product/presentation/pages/receipt_scanner_page.dart';

class DashboardPage extends StatelessWidget {
  const DashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProductViewModel>();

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
            // DURUM KARTLARI
            Row(
              children: [
                _buildStatusCard(
                  'Kritik',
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
              'Ürünlerim',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),

            // ÜRÜN LİSTESİ
            viewModel.products.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 40),
                      child: Text('Henüz ürün yok.'),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: viewModel.products.length,
                    itemBuilder: (context, index) {
                      final product = viewModel.products[index];
                      return Card(
                        child: ListTile(
                          leading: Icon(
                            Icons.inventory_2,
                            color: product.isCritical
                                ? Colors.red
                                : Colors.green,
                          ),
                          title: Text(
                            product.name,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text('Stok: ${product.stock}'),
                          // --- GÜNCELLENEN BUTON ALANI ---
                          trailing: Wrap(
                            spacing: 0,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.remove_circle_outline,
                                  color: Colors.orange,
                                ),
                                onPressed: product.stock > 0
                                    ? () => viewModel.updateProductStock(
                                        product.id,
                                        product.stock - 1,
                                      )
                                    : null,
                              ),
                              Text(
                                '${product.stock}',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.add_circle_outline,
                                  color: Colors.green,
                                ),
                                onPressed: () => viewModel.updateProductStock(
                                  product.id,
                                  product.stock + 1,
                                ),
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline,
                                  color: Colors.grey,
                                ),
                                onPressed: () =>
                                    viewModel.deleteProduct(product.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),

      // ÇOKLU BUTON SİSTEMİ (Floating Action Button Menu)
      floatingActionButton: Column(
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
              style: TextStyle(color: color, fontWeight: FontWeight.bold),
            ),
            Text(
              count,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
