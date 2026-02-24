import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodels/product_viewmodel.dart';

// Gelişmiş Özellikler
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});

  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _stockController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  // --- ÖZELLİK: Fişten Tarih Okuma (OCR) ---
  Future<void> _scanReceipt() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image == null) return;

    final inputImage = InputImage.fromFilePath(image.path);
    final RecognizedText recognizedText = await _textRecognizer.processImage(
      inputImage,
    );

    // Basit bir tarih yakalayıcı (Örn: 24.02.2026)
    RegExp dateRegExp = RegExp(r"(\d{2})[./](\d{2})[./](\d{4})");
    for (TextBlock block in recognizedText.blocks) {
      for (TextLine line in block.lines) {
        if (dateRegExp.hasMatch(line.text)) {
          String match = dateRegExp.firstMatch(line.text)!.group(0)!;
          setState(() {
            _selectedDate = DateFormat(
              'dd.MM.yyyy',
            ).parse(match.replaceAll('/', '.'));
          });
          break;
        }
      }
    }
  }

  // --- ÖZELLİK: Barkod Okuma ---
  void _openBarcodeScanner() {
    showModalBottomSheet(
      context: context,
      builder: (context) => MobileScanner(
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            debugPrint('Barkod bulundu: ${barcode.rawValue}');
            // Burada barkod veritabanından isim çekilebilir
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  // --- ÖZELLİK: Manuel Tarih Seçimi (Geriye Kapalı) ---
  Future<void> _selectDate(BuildContext context) async {
    final DateTime now = DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(now) ? now : _selectedDate,
      firstDate: now,
      lastDate: DateTime(2100),
      locale: const Locale('tr', 'TR'),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ürün Ekle')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Hızlı İşlem Butonları (Kamera Özellikleri)
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  ElevatedButton.icon(
                    onPressed: _openBarcodeScanner,
                    icon: const Icon(Icons.qr_code_scanner),
                    label: const Text("Barkod"),
                  ),
                  ElevatedButton.icon(
                    onPressed: _scanReceipt,
                    icon: const Icon(Icons.receipt_long),
                    label: const Text("Fiş Oku"),
                  ),
                ],
              ),
              const Divider(height: 40),
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Ürün Adı',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(
                  labelText: 'Stok',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),
              ListTile(
                title: Text(
                  "SKT: ${DateFormat('dd.MM.yyyy').format(_selectedDate)}",
                ),
                trailing: const Icon(Icons.calendar_today),
                onTap: () => _selectDate(context),
                tileColor: Colors.green.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    context.read<ProductViewModel>().addProduct(
                      _nameController.text,
                      _selectedDate,
                      int.parse(_stockController.text),
                    );
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text("KAYDET VE BİLDİRİM KUR"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
