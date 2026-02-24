import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "../viewmodels/product_viewmodel.dart";
import "../../domain/models/product.dart";

class EditProductPage extends StatefulWidget {
  final int index;
  final Product product;
  const EditProductPage({
    super.key,
    required this.index,
    required this.product,
  });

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
    // Mevcut ürün bilgilerini kutucuklara dolduruyoruz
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
      appBar: AppBar(title: const Text("Urunu Duzenle")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(labelText: "Urun Adi"),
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
                if (date != null) setState(() => selectedDate = date);
              },
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
                onPressed: () {
                  // HATAYI DÜZELTEN KISIM: Tek bir Product objesi oluşturup gönderiyoruz
                  final updatedProduct = Product(
                    id: widget.product.id,
                    name: nameCtrl.text,
                    expiryDate: selectedDate,
                    stock: int.tryParse(stockCtrl.text) ?? 1,
                    category: widget.product.category,
                    createdAt: widget.product.createdAt,
                  );

                  context.read<ProductViewModel>().updateProduct(
                    updatedProduct,
                  );
                  Navigator.pop(context);
                },
                child: const Text(
                  "Guncelle",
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
