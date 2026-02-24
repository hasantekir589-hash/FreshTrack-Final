import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'package:freshtrack/features/product/data/models/product_model.dart';
import 'package:freshtrack/features/product/presentation/viewmodels/product_viewmodel.dart';

class EditProductPage extends StatefulWidget {
  final ProductModel product;

  const EditProductPage({super.key, required this.product});

  @override
  State<EditProductPage> createState() => _EditProductPageState();
}

class _EditProductPageState extends State<EditProductPage> {
  late TextEditingController nameCtrl;
  late TextEditingController stockCtrl;
  late DateTime selectedDate;

  @override
  void initState() {
    super.initState();

    nameCtrl = TextEditingController(text: widget.product.name);
    stockCtrl = TextEditingController(text: widget.product.stock.toString());
    selectedDate = widget.product.expiryDate;
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    stockCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ürünü Düzenle")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Ürün Adı"),
            ),
            TextField(
              controller: stockCtrl,
              decoration: const InputDecoration(labelText: "Stok"),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 20),
            ListTile(
              leading: const Icon(Icons.calendar_month),
              title: Text("SKT: ${selectedDate.toString().split(' ')[0]}"),
              onTap: () async {
                final date = await showDatePicker(
                  context: context,
                  initialDate: selectedDate,
                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                  lastDate: DateTime(2030),
                );

                if (date != null) {
                  setState(() => selectedDate = date);
                }
              },
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () {
                  final updatedProduct = widget.product.copyWith(
                    name: nameCtrl.text,
                    stock: int.tryParse(stockCtrl.text) ?? 1,
                    expiryDate: selectedDate,
                  );

                  context.read<ProductViewModel>().updateProduct(
                    updatedProduct,
                  );

                  Navigator.pop(context);
                },
                child: const Text(
                  "Güncelle",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
