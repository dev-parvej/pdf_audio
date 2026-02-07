import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PDFService {
  PdfDocument? _document;
  String? _currentFilePath;

  String? get currentFilePath => _currentFilePath;
  int get pageCount => _document?.pages.count ?? 0;

  Future<bool> loadPDF(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) {
        return false;
      }

      final bytes = await file.readAsBytes();
      _document = PdfDocument(inputBytes: bytes);
      _currentFilePath = filePath;
      return true;
    } catch (e) {
      print('Error loading PDF: $e');
      return false;
    }
  }

  String extractTextFromPage(int pageIndex) {
    if (_document == null || pageIndex < 0 || pageIndex >= pageCount) {
      return '';
    }

    try {
      final page = _document!.pages[pageIndex];
      final textExtractor = PdfTextExtractor(_document!);
      final text = textExtractor.extractText(startPageIndex: pageIndex, endPageIndex: pageIndex);
      return text.trim();
    } catch (e) {
      print('Error extracting text from page $pageIndex: $e');
      return '';
    }
  }

  List<String> extractAllPagesText() {
    if (_document == null) return [];

    final texts = <String>[];
    for (int i = 0; i < pageCount; i++) {
      texts.add(extractTextFromPage(i));
    }
    return texts;
  }

  void dispose() {
    _document?.dispose();
    _document = null;
    _currentFilePath = null;
  }
}
