import "package:flutter/material.dart";
import "package:provider/provider.dart";
import "../../../product/presentation/viewmodels/product_viewmodel.dart";

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ProductViewModel>();
    return Scaffold(
      appBar: AppBar(title: const Text("Ayarlar")),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text("Karanlik Tema"),
            secondary: const Icon(Icons.dark_mode),
            value: vm.isDarkMode,
            onChanged: (v) => vm.toggleTheme(),
          ),
          const ListTile(
            leading: Icon(Icons.notifications_active),
            title: Text("Bildirimler"),
            subtitle: Text("SKT Yaklasinca Uyar"),
          ),
        ],
      ),
    );
  }
}
