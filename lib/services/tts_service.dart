import 'package:flutter_tts/flutter_tts.dart';

enum TTSState { playing, paused, stopped }

class TTSService {
  final FlutterTts _flutterTts = FlutterTts();

  TTSState _state = TTSState.stopped;
  double _speechRate = 0.5; // Android TTS: 0.0-1.0 range, 0.5 is normal
  String _currentText = '';
  Map<String, String>? _currentVoice;
  List<Map<String, String>> _availableVoices = [];

  Function()? onComplete;
  Function(TTSState)? onStateChange;
  Function()? onRateChanged; // Callback to restart speech after rate change

  TTSState get state => _state;
  double get speechRate => _speechRate;
  Map<String, String>? get currentVoice => _currentVoice;
  List<Map<String, String>> get availableVoices => _availableVoices;

  Future<void> initialize() async {
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setSpeechRate(_speechRate);
    await _flutterTts.setVolume(1.0);
    await _flutterTts.setPitch(1.0);

    // Load available voices
    await _loadVoices();

    _flutterTts.setCompletionHandler(() {
      _state = TTSState.stopped;
      onStateChange?.call(_state);
      onComplete?.call();
    });

    _flutterTts.setCancelHandler(() {
      _state = TTSState.stopped;
      onStateChange?.call(_state);
    });

    _flutterTts.setPauseHandler(() {
      _state = TTSState.paused;
      onStateChange?.call(_state);
    });

    _flutterTts.setContinueHandler(() {
      _state = TTSState.playing;
      onStateChange?.call(_state);
    });

    _flutterTts.setErrorHandler((msg) {
      print('TTS Error: $msg');
      _state = TTSState.stopped;
      onStateChange?.call(_state);
    });
  }

  Future<void> _loadVoices() async {
    try {
      final voices = await _flutterTts.getVoices;
      if (voices != null) {
        _availableVoices = List<Map<String, String>>.from(
          voices.map((v) => Map<String, String>.from(v as Map)),
        );
        // Filter to English voices for better UX
        _availableVoices = _availableVoices
            .where((v) => v['locale']?.startsWith('en') ?? false)
            .toList();
      }
    } catch (e) {
      print('Error loading voices: $e');
    }
  }

  Future<void> speak(String text) async {
    if (text.isEmpty) {
      onComplete?.call();
      return;
    }

    _currentText = text;
    _state = TTSState.playing;
    onStateChange?.call(_state);
    await _flutterTts.speak(text);
  }

  Future<void> pause() async {
    if (_state == TTSState.playing) {
      await _flutterTts.pause();
      _state = TTSState.paused;
      onStateChange?.call(_state);
    }
  }

  Future<void> resume() async {
    if (_state == TTSState.paused) {
      // flutter_tts doesn't have a direct resume, so we need to stop and replay
      // For Android, pause/resume is supported natively
      await _flutterTts.speak(_currentText);
      _state = TTSState.playing;
      onStateChange?.call(_state);
    }
  }

  Future<void> stop() async {
    await _flutterTts.stop();
    _state = TTSState.stopped;
    _currentText = '';
    onStateChange?.call(_state);
  }

  Future<void> setSpeechRate(double rate) async {
    // Android TTS uses 0.0-1.0 range where 0.5 is normal speed
    _speechRate = rate.clamp(0.1, 1.0);
    await _flutterTts.setSpeechRate(_speechRate);

    // If currently playing, restart with new rate
    if (_state == TTSState.playing && _currentText.isNotEmpty) {
      await _flutterTts.stop();
      await _flutterTts.speak(_currentText);
    }
  }

  Future<void> setVoice(Map<String, String> voice) async {
    _currentVoice = voice;
    await _flutterTts.setVoice(voice);

    // If currently playing, restart with new voice
    if (_state == TTSState.playing && _currentText.isNotEmpty) {
      await _flutterTts.stop();
      await _flutterTts.speak(_currentText);
    }
  }

  Future<List<dynamic>> getAvailableLanguages() async {
    return await _flutterTts.getLanguages;
  }

  Future<List<Map<String, String>>> getVoices() async {
    if (_availableVoices.isEmpty) {
      await _loadVoices();
    }
    return _availableVoices;
  }

  void dispose() {
    _flutterTts.stop();
  }
}
