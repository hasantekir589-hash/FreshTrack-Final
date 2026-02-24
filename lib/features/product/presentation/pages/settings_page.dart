import "package:flutter/material.dart";

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Ayarlar")),
      body: ListView(
        children: [
          const ListTile(leading: Icon(Icons.notifications), title: Text("Bildirimler"), subtitle: Text("Aktif")),
          ListTile(
            leading: const Icon(Icons.exit_to_app, color: Colors.red),
            title: const Text("Kullanýcý Deðiþtir", style: TextStyle(color: Colors.red)),
            onTap: () {
              // Kullanýcý deðiþtirme mantýðý buraya
              Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }
}
