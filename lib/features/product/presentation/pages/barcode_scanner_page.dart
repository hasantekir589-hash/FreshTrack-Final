import 'package:flutter/material.dart';
import 'package:freshtrack/features/product/presentation/viewmodels/product_viewmodel.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:provider/provider.dart';
// Yeni merkezi yapıya göre import düzeltildi


class BarcodeScannerPage extends StatelessWidget {
  const BarcodeScannerPage({super.key});

  @override
  Widget build(BuildContext context) {
    // ViewModel erişimi
    final viewModel = context.read<ProductViewModel>();

    return Scaffold(
      appBar: AppBar(title: const Text('Barkod Tara')),
      body: MobileScanner(
        onDetect: (capture) async {
          final List<Barcode> barcodes = capture.barcodes;
          if (barcodes.isNotEmpty) {
            final String code = barcodes.first.rawValue ?? "";
            
            // ViewModel'e eklediğimiz metod çağrılıyor
            final String? productName = await viewModel.fetchProductName(code);

            if (context.mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Ürün: ${productName ?? "Bilinmiyor"}')),
              );
              // Sonucu geri döndür
              Navigator.pop(context, productName);
            }
          }
        },
      ),
    );
  }
}