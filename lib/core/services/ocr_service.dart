import "package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart";

class OCRService {
  final _textRecognizer = TextRecognizer(script: TextRecognitionScript.latin);
  Future<List<String>> scanReceipt(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);
    final RecognizedText recognizedText = await _textRecognizer.processImage(
      inputImage,
    );
    List<String> lines = [];
    for (TextBlock block in recognizedText.blocks) {
      for (TextLine line in block.lines) {
        lines.add(line.text);
      }
    }
    return lines;
  }

  void dispose() => _textRecognizer.close();
}
