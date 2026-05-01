import 'dart:async';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:permission_handler/permission_handler.dart';

class SpeechService {
  final SpeechToText _speech = SpeechToText();
  bool _isInitialized = false;
  bool _isListening = false;

  Function()? onResult;
  Function()? onListeningStart;
  Function()? onListeningStop;

  Future<void> dispose() async {
    await stopListening();
    _isInitialized = false;
    // 清除所有回调，防止内存泄漏
    onResult = null;
    onListeningStart = null;
    onListeningStop = null;
  }

  Future<bool> initialize() async {
    if (_isInitialized) return true;

    final status = await Permission.microphone.request();
    if (!status.isGranted) return false;

    _isInitialized = await _speech.initialize(
      onStatus: (status) {
        if (status == 'done' || status == 'notListening') {
          _isListening = false;
          onListeningStop?.call();
        }
      },
      onError: (error) {
        _isListening = false;
        onListeningStop?.call();
      },
    );

    return _isInitialized;
  }

  Future<void> startListening({Function(String)? onWord}) async {
    if (!_isInitialized) {
      final success = await initialize();
      if (!success) return;
    }

    if (_isListening) return;

    _isListening = true;
    onListeningStart?.call();

    await _speech.listen(
      onResult: (result) {
        if (result.finalResult) {
          final text = result.recognizedWords.toLowerCase();
          onResult?.call();
          _checkForCaptureCommand(text);
        }
      },
      listenFor: const Duration(seconds: 30),
      pauseFor: const Duration(seconds: 3),
      partialResults: true,
      localeId: 'zh_CN',
    );
  }

  void _checkForCaptureCommand(String text) {
    final commands = ['拍照', '茄子', '笑一个', '拍照吧', '开始', 'cheese', 'capture'];
    for (final cmd in commands) {
      if (text.contains(cmd)) {
        onResult?.call();
        break;
      }
    }
  }

  Future<void> stopListening() async {
    if (!_isListening) return;
    await _speech.stop();
    _isListening = false;
    onListeningStop?.call();
  }

  bool get isListening => _isListening;
  bool get isInitialized => _isInitialized;
}
