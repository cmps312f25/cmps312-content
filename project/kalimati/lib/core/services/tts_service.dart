import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

/// Text-to-Speech service for pronunciation
class TtsService {
  final FlutterTts _tts;

  TtsService() : _tts = FlutterTts() {
    _initialize();
  }

  void _initialize() {
    _tts.setVolume(1.0);
    _tts.setPitch(1.0);
    _tts.setSpeechRate(0.45);
  }

  /// Speak text with automatic language detection
  Future<void> speak(String text) async {
    if (text.trim().isEmpty) return;

    // Detect if text contains Arabic characters
    final isArabic = RegExp(r'[\u0600-\u06FF]').hasMatch(text);
    final langCode = isArabic ? 'ar-SA' : 'en-US';

    await _tts.setLanguage(langCode);

    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (e) {
      // Silently fail if TTS not available
    }
  }

  /// Stop speaking
  Future<void> stop() async {
    try {
      await _tts.stop();
    } catch (e) {
      // Silently fail
    }
  }

  /// Dispose resources
  void dispose() {
    stop();
  }
}

/// Provider for TTS service
final ttsServiceProvider = Provider<TtsService>((ref) {
  final service = TtsService();
  ref.onDispose(() => service.dispose());
  return service;
});
