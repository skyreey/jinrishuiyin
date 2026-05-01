import 'dart:typed_data';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:permission_handler/permission_handler.dart';

class CameraService {
  CameraController? _controller;
  List<CameraDescription>? _cameras;
  bool _isInitialized = false;
  FlashMode _currentFlashMode = FlashMode.off;

  bool get isInitialized => _isInitialized;
  CameraController? get controller => _controller;
  FlashMode get flashMode => _currentFlashMode;

  static Future<bool> requestPermission() async {
    final status = await Permission.camera.request();
    return status.isGranted;
  }

  static Future<bool> checkPermission() async {
    return await Permission.camera.isGranted;
  }

  Future<void> initialize({ResolutionPreset resolution = ResolutionPreset.high, bool enableAudio = false}) async {
    if (_isInitialized) return;

    final hasPermission = await requestPermission();
    if (!hasPermission) {
      throw Exception('Camera permission not granted');
    }

    _cameras = await availableCameras();
    if (_cameras == null || _cameras!.isEmpty) {
      throw Exception('No cameras available');
    }

    final backCamera = _cameras!.firstWhere(
      (cam) => cam.lensDirection == CameraLensDirection.back,
      orElse: () => _cameras!.first,
    );

    _controller = CameraController(
      backCamera,
      resolution,
      enableAudio: enableAudio,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await _controller!.initialize();
    _isInitialized = true;
  }

  Future<Uint8List?> takePicture() async {
    if (!_isInitialized || _controller == null) {
      throw Exception('Camera not initialized');
    }

    try {
      final XFile file = await _controller!.takePicture();
      return await file.readAsBytes();
    } catch (e) {
      return null;
    }
  }

  Future<List<Uint8List>> takeBurst(int count, {int maxRetries = 3}) async {
    if (!_isInitialized || _controller == null) {
      throw Exception('Camera not initialized');
    }

    final results = <Uint8List>[];
    const retryDelay = Duration(milliseconds: 200);

    for (int i = 0; i < count; i++) {
      Uint8List? bytes;
      int retries = 0;

      while (retries < maxRetries && bytes == null) {
        try {
          bytes = await takePicture();
          if (bytes == null) {
            retries++;
            await Future.delayed(retryDelay);
          }
        } catch (e) {
          retries++;
          if (retries < maxRetries) {
            await Future.delayed(retryDelay);
          }
        }
      }

      if (bytes != null) {
        results.add(bytes);
      }

      if (i < count - 1) {
        await Future.delayed(const Duration(milliseconds: 100));
      }
    }

    return results;
  }

  Future<void> switchCamera() async {
    if (_cameras == null || _cameras!.length < 2) return;

    final currentDirection = _controller?.description.lensDirection;
    final newCamera = _cameras!.firstWhere(
      (cam) => cam.lensDirection != currentDirection,
      orElse: () => _cameras!.first,
    );

    await _controller?.dispose();
    _controller = CameraController(
      newCamera,
      ResolutionPreset.high,
      enableAudio: false,
    );
    await _controller!.initialize();
  }

  Future<void> setFlashMode(FlashMode mode) async {
    if (_controller == null || !_isInitialized) return;
    try {
      await _controller!.setFlashMode(mode);
      _currentFlashMode = mode;
    } catch (e) {
      // Flash mode not supported on this device
    }
  }

  FlashMode nextFlashMode() {
    switch (_currentFlashMode) {
      case FlashMode.off:
        return FlashMode.torch;
      case FlashMode.torch:
        return FlashMode.auto;
      case FlashMode.auto:
        return FlashMode.off;
      default:
        return FlashMode.off;
    }
  }

  String getFlashModeIcon(FlashMode mode) {
    switch (mode) {
      case FlashMode.off:
        return '⚫';
      case FlashMode.torch:
        return '💡';
      case FlashMode.auto:
        return '🔆';
      default:
        return '⚫';
    }
  }

  Future<void> startVideoRecording() async {
    if (_controller == null || !_isInitialized) {
      throw Exception('Camera not initialized');
    }
    try {
      await _controller!.startVideoRecording();
    } catch (e) {
      throw Exception('Failed to start video recording: $e');
    }
  }

  Future<File?> stopVideoRecording() async {
    if (_controller == null || !_isInitialized) {
      return null;
    }
    try {
      final file = await _controller!.stopVideoRecording();
      return File(file.path);
    } catch (e) {
      return null;
    }
  }

  bool get isRecordingVideo => _controller?.value.isRecordingVideo ?? false;

  Future<void> dispose() async {
    await _controller?.dispose();
    _controller = null;
    _isInitialized = false;
  }
}
