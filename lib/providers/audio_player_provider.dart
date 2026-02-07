import 'package:flutter/foundation.dart';
import '../services/pdf_service.dart';
import '../services/tts_service.dart';
import '../services/bookmark_service.dart';

class AudioPlayerProvider extends ChangeNotifier {
  final PDFService _pdfService = PDFService();
  final TTSService _ttsService = TTSService();
  final BookmarkService _bookmarkService = BookmarkService();

  bool _isInitialized = false;
  bool _isPdfLoaded = false;
  int _currentPage = 0;
  String? _pdfPath;
  String? _pdfName;

  PDFService get pdfService => _pdfService;
  TTSService get ttsService => _ttsService;
  BookmarkService get bookmarkService => _bookmarkService;

  bool get isInitialized => _isInitialized;
  bool get isPdfLoaded => _isPdfLoaded;
  int get currentPage => _currentPage;
  int get pageCount => _pdfService.pageCount;
  String? get pdfPath => _pdfPath;
  String? get pdfName => _pdfName;
  TTSState get ttsState => _ttsService.state;
  double get speechRate => _ttsService.speechRate;
  Map<String, String>? get currentVoice => _ttsService.currentVoice;
  List<Map<String, String>> get availableVoices => _ttsService.availableVoices;

  Future<void> initialize() async {
    if (_isInitialized) return;

    await _ttsService.initialize();

    _ttsService.onComplete = _onTtsComplete;
    _ttsService.onStateChange = (_) => notifyListeners();

    _isInitialized = true;
    notifyListeners();
  }

  Future<bool> loadPdf(String filePath, String fileName) async {
    final success = await _pdfService.loadPDF(filePath);
    if (success) {
      _isPdfLoaded = true;
      _pdfPath = filePath;
      _pdfName = fileName;
      _currentPage = 0;

      // Try to restore last position
      final lastPosition = await _bookmarkService.getLastPosition(filePath);
      if (lastPosition != null && lastPosition < pageCount) {
        _currentPage = lastPosition;
      }

      notifyListeners();
    }
    return success;
  }

  void setCurrentPage(int page) {
    if (page >= 0 && page < pageCount) {
      _currentPage = page;
      notifyListeners();
    }
  }

  Future<void> playFromCurrentPage() async {
    if (!_isPdfLoaded) return;

    final text = _pdfService.extractTextFromPage(_currentPage);
    if (text.isEmpty) {
      // If current page has no text, try next page
      _onTtsComplete();
      return;
    }

    await _ttsService.speak(text);
  }

  Future<void> pause() async {
    await _ttsService.pause();
    await _saveCurrentPosition();
  }

  Future<void> resume() async {
    await _ttsService.resume();
  }

  Future<void> stop() async {
    await _ttsService.stop();
    await _saveCurrentPosition();
  }

  Future<void> togglePlayPause() async {
    switch (_ttsService.state) {
      case TTSState.playing:
        await pause();
        break;
      case TTSState.paused:
        await resume();
        break;
      case TTSState.stopped:
        await playFromCurrentPage();
        break;
    }
  }

  Future<void> nextPage() async {
    if (_currentPage < pageCount - 1) {
      final wasPlaying = _ttsService.state == TTSState.playing;
      if (wasPlaying) {
        await _ttsService.stop();
      }

      _currentPage++;
      notifyListeners();

      if (wasPlaying) {
        await playFromCurrentPage();
      }
    }
  }

  Future<void> previousPage() async {
    if (_currentPage > 0) {
      final wasPlaying = _ttsService.state == TTSState.playing;
      if (wasPlaying) {
        await _ttsService.stop();
      }

      _currentPage--;
      notifyListeners();

      if (wasPlaying) {
        await playFromCurrentPage();
      }
    }
  }

  Future<void> setSpeechRate(double rate) async {
    await _ttsService.setSpeechRate(rate);
    notifyListeners();
  }

  Future<void> setVoice(Map<String, String> voice) async {
    await _ttsService.setVoice(voice);
    notifyListeners();
  }

  Future<List<Map<String, String>>> getVoices() async {
    return await _ttsService.getVoices();
  }

  Future<void> saveBookmark() async {
    if (_pdfPath == null || _pdfName == null) return;

    final bookmark = Bookmark(
      pdfPath: _pdfPath!,
      pdfName: _pdfName!,
      pageNumber: _currentPage,
      timestamp: DateTime.now(),
    );

    await _bookmarkService.saveBookmark(bookmark);
  }

  Future<void> _saveCurrentPosition() async {
    if (_pdfPath != null) {
      await _bookmarkService.saveLastPosition(_pdfPath!, _currentPage);
    }
  }

  void _onTtsComplete() {
    // Auto-advance to next page when reading is complete
    if (_currentPage < pageCount - 1) {
      _currentPage++;
      notifyListeners();
      playFromCurrentPage();
    } else {
      // Reached the end of the PDF
      _saveCurrentPosition();
    }
  }

  void closePdf() {
    _ttsService.stop();
    _pdfService.dispose();
    _isPdfLoaded = false;
    _pdfPath = null;
    _pdfName = null;
    _currentPage = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _ttsService.dispose();
    _pdfService.dispose();
    super.dispose();
  }
}
