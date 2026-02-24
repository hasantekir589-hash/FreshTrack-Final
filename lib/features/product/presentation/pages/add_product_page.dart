import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../viewmodels/product_viewmodel.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/services/notification_service.dart';

class AddProductPage extends StatefulWidget {
  const AddProductPage({super.key});
  @override
  State<AddProductPage> createState() => _AddProductPageState();
}

class _AddProductPageState extends State<AddProductPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _stockController = TextEditingController();

  // Varsayılan olarak bugün saat 09:00
  DateTime _selectedDateTime = DateTime(
    DateTime.now().year,
    DateTime.now().month,
    DateTime.now().day,
    9,
    0,
  );

  final TextRecognizer _textRecognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  // Tarih ve Saat Seçici (Geçmiş Engelleyicili)
  Future<void> _selectDateTime(BuildContext context) async {
    final DateTime now = DateTime.now();

    // 1. Tarih Seçimi
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDateTime.isBefore(now) ? now : _selectedDateTime,
      firstDate: now,
      lastDate: DateTime(2100),
      locale: const Locale('tr', 'TR'),
    );

    if (pickedDate != null) {
      // 2. Saat Seçimi
      final TimeOfDay? pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
      );

      if (pickedTime != null) {
        final DateTime finalDateTime = DateTime(
          pickedDate.year,
          pickedDate.month,
          pickedDate.day,
          pickedTime.hour,
          pickedTime.minute,
        );

        // Geçmiş Zaman Kontrolü
        if (finalDateTime.isBefore(now)) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Hata: Geçmiş bir saat seçemezsiniz!'),
                backgroundColor: Colors.red,
              ),
            );
          }
          return;
        }

        setState(() => _selectedDateTime = finalDateTime);
      }
    }
  }

  Future<void> _scanReceipt() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    if (image == null) return;
    final inputImage = InputImage.fromFilePath(image.path);
    final RecognizedText recognizedText = await _textRecognizer.processImage(
      inputImage,
    );

    RegExp dateRegExp = RegExp(r"(\d{2})[./](\d{2})[./](\d{4})");
    for (TextBlock block in recognizedText.blocks) {
      for (TextLine line in block.lines) {
        if (dateRegExp.hasMatch(line.text)) {
          String match = dateRegExp.firstMatch(line.text)!.group(0)!;
          setState(() {
            _selectedDateTime = DateFormat(
              'dd.MM.yyyy',
            ).parse(match.replaceAll('/', '.'));
            // Fişten okununca varsayılan saat 09:00 olsun
            _selectedDateTime = DateTime(
              _selectedDateTime.year,
              _selectedDateTime.month,
              _selectedDateTime.day,
              9,
              0,
            );
          });
          break;
        }
      }
    }
  }

  void _openBarcodeScanner() {
    showModalBottomSheet(
      context: context,
      builder: (context) => MobileScanner(
        onDetect: (capture) {
          final List<Barcode> barcodes = capture.barcodes;
          for (final barcode in barcodes) {
            debugPrint('Barkod bulundu: ${barcode.rawValue}');
            Navigator.pop(context);
          }
        },
      ),
    );
  }

  @override
  void dispose() {
    _textRecognizer.close();
    _nameController.dispose();
    _stockController.dispose();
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
                validator: (value) =>
                    value == null || value.isEmpty ? 'İsim boş olamaz' : null,
              ),
              const SizedBox(height: 20),
              TextFormField(
                controller: _stockController,
                decoration: const InputDecoration(
                  labelText: 'Stok',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    value == null || value.isEmpty ? 'Stok girmelisiniz' : null,
              ),
              const SizedBox(height: 20),
              // Tarih ve Saat Bilgi Kartı
              ListTile(
                title: Text(
                  "Hatırlatma Zamanı:",
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
                subtitle: Text(
                  DateFormat('dd.MM.yyyy - HH:mm').format(_selectedDateTime),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                trailing: const Icon(Icons.alarm_add, color: Colors.green),
                onTap: () => _selectDateTime(context),
                tileColor: Colors.green.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final name = _nameController.text;

                    // 1. Veritabanına kaydet
                    await context.read<ProductViewModel>().addProduct(
                      name,
                      _selectedDateTime,
                      int.parse(_stockController.text),
                    );

                    // 2. Anlık başarı bildirimi
                    await NotificationService().showNotification(
                      id: 0,
                      title: 'Ürün Eklendi! ✅',
                      body: '$name takibe alındı.',
                    );

                    // 3. Planlanmış Hatırlatıcı (Tam seçilen saatte)
                    await NotificationService().scheduleNotification(
                      id: name.hashCode,
                      title: 'Tazelik Uyarısı! 🍏',
                      body: '$name için son kullanma tarihi yaklaşıyor!',
                      scheduledDate: _selectedDateTime,
                    );

                    if (mounted) Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                ),
                child: const Text("KAYDET VE HATIRLATICI KUR"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
