import 'package:flutter/material.dart';
import 'package:freshtrack/features/product/data/models/product_model.dart';
import 'package:provider/provider.dart';
import '../viewmodels/product_viewmodel.dart';

class ProductListPage extends StatelessWidget {
  const ProductListPage({super.key});

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<ProductViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text("Tüm Ürünler")),
      body: ListView.builder(
        itemCount: viewModel.products.length,
        itemBuilder: (context, index) =>
            ListTile(title: Text(viewModel.products[index].name)),
      ),
    );
  }
}
