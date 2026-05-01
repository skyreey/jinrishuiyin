import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import '../core/camera/camera_service.dart';

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  final CameraService _cameraService = CameraService();
  bool _isLoading = true;
  String? _errorMessage;
  bool _isRecording = false;
  int _recordingSeconds = 0;
  Timer? _recordingTimer;
  FlashMode _currentFlashMode = FlashMode.off;

  // New modes
  bool _isSlowMo = false;
  bool _isTimeLapse = false;
  int _timeLapseInterval = 3; // seconds between captures
  Timer? _timeLapseTimer;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    try {
      await _cameraService.initialize();
      await _cameraService.setFlashMode(FlashMode.off);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleRecording() async {
    if (_isTimeLapse) {
      _toggleTimeLapse();
      return;
    }

    if (_isRecording) {
      await _stopRecording();
    } else {
      await _startRecording();
    }
  }

  Future<void> _startRecording() async {
    try {
      await _cameraService.startVideoRecording();
      setState(() {
        _isRecording = true;
        _recordingSeconds = 0;
      });
      _recordingTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          _recordingSeconds++;
        });
      });
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to start recording: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _stopRecording() async {
    _recordingTimer?.cancel();
    setState(() {
      _isRecording = false;
    });

    try {
      final file = await _cameraService.stopVideoRecording();
      if (file != null) {
        await _saveVideo(file);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Video saved'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to save video: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _toggleSlowMo() {
    setState(() {
      _isSlowMo = !_isSlowMo;
      if (_isSlowMo) {
        _isTimeLapse = false;
      }
    });
  }

  void _toggleTimeLapse() {
    if (_isRecording) {
      // Stop time lapse
      _timeLapseTimer?.cancel();
      setState(() {
        _isTimeLapse = false;
        _isRecording = false;
      });
      return;
    }

    setState(() {
      _isTimeLapse = !_isTimeLapse;
      if (_isTimeLapse) {
        _isSlowMo = false;
        _startTimeLapse();
      }
    });
  }

  void _startTimeLapse() async {
    setState(() {
      _isRecording = true;
      _recordingSeconds = 0;
    });

    _timeLapseTimer = Timer.periodic(
      Duration(seconds: _timeLapseInterval),
      (timer) async {
        try {
          // Capture frame for time lapse
          final bytes = await _cameraService.takePicture();
          if (bytes != null) {
            await _saveTimeLapseFrame(bytes);
            setState(() {
              _recordingSeconds++;
            });
          }
        } catch (e) {
          // Frame capture failed
        }
      },
    );
  }

  Future<void> _saveTimeLapseFrame(Uint8List bytes) async {
    final directory = await getExternalStorageDirectory();
    if (directory == null) return;

    final timeLapseDir = Directory('${directory.path}/WatermarkCamera/TimeLapse');
    if (!await timeLapseDir.exists()) {
      await timeLapseDir.create(recursive: true);
    }

    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final file = File('${timeLapseDir.path}/TL_$timestamp.jpg');
    await file.writeAsBytes(bytes);
  }

  void _showTimeLapseSettings() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[850],
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Time Lapse Settings', style: TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 16),
            const Text('Interval (seconds between frames)', style: TextStyle(color: Colors.white)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildIntervalButton(1),
                _buildIntervalButton(3),
                _buildIntervalButton(5),
                _buildIntervalButton(10),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Done'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntervalButton(int seconds) {
    final isSelected = _timeLapseInterval == seconds;
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: isSelected ? Colors.blue : Colors.grey[700],
      ),
      onPressed: () {
        setState(() {
          _timeLapseInterval = seconds;
        });
      },
      child: Text('${seconds}s'),
    );
  }

  void _toggleFlash() async {
    final nextMode = _cameraService.nextFlashMode();
    await _cameraService.setFlashMode(nextMode);
    setState(() {
      _currentFlashMode = nextMode;
    });
  }

  String _formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    final buffer = StringBuffer();
    buffer.write(mins.toString().padLeft(2, '0'));
    buffer.write(':');
    buffer.write(secs.toString().padLeft(2, '0'));
    return buffer.toString();
  }

  @override
  void dispose() {
    _recordingTimer?.cancel();
    _timeLapseTimer?.cancel();
    _cameraService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildCameraPreview(),
          ),
          SafeArea(child: _buildTopBar()),
          _buildRecordingIndicator(),
          _buildModeIndicator(),
          _buildBottomControls(),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_cameraService.controller == null) return const SizedBox();

    return Center(
      child: AspectRatio(
        aspectRatio: 1 / _cameraService.controller!.value.aspectRatio,
        child: CameraPreview(_cameraService.controller!),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Row(
            children: [
              // Flash
              IconButton(
                icon: Icon(
                  _currentFlashMode == FlashMode.torch
                      ? Icons.flash_on
                      : Icons.flash_off,
                  color: _currentFlashMode == FlashMode.torch
                      ? Colors.yellow
                      : Colors.white,
                ),
                onPressed: _toggleFlash,
              ),
              // Slow Mo
              _buildModeButton(
                icon: Icons.slow_motion_video,
                label: 'SLOW',
                isActive: _isSlowMo,
                onTap: _toggleSlowMo,
              ),
              // Time Lapse
              _buildModeButton(
                icon: Icons.timelapse,
                label: 'TL',
                isActive: _isTimeLapse,
                onTap: _isTimeLapse ? _toggleTimeLapse : _showTimeLapseSettings,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildModeButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        margin: const EdgeInsets.only(left: 8),
        decoration: BoxDecoration(
          color: isActive ? Colors.blue : Colors.black54,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordingIndicator() {
    if (!_isRecording) return const SizedBox();

    return Positioned(
      top: 100,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: _isTimeLapse ? Colors.purple : Colors.red,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  animation: _isTimeLapse
                      ? null
                      : const AlwaysStoppedAnimation<double>(1.0),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _isTimeLapse
                    ? 'TIMELAPSE $_recordingSeconds'
                    : _formatDuration(_recordingSeconds),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (_isSlowMo) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Text(
                    'SLOW',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeIndicator() {
    if (_isSlowMo || _isTimeLapse) return const SizedBox();

    return Positioned(
      top: 150,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: Colors.black54,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.videocam, color: Colors.white, size: 16),
              const SizedBox(width: 4),
              const Text(
                'VIDEO',
                style: TextStyle(color: Colors.white, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 40,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          const SizedBox(width: 60),
          GestureDetector(
            onTap: _toggleRecording,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white,
                  width: 4,
                ),
              ),
              child: Center(
                child: Container(
                  width: _isRecording ? 32 : 64,
                  height: _isRecording ? 32 : 64,
                  decoration: BoxDecoration(
                    color: Colors.red,
                    borderRadius: BorderRadius.circular(_isRecording ? 8 : 32),
                  ),
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.flip_camera_ios, color: Colors.white, size: 32),
            onPressed: () async {
              await _cameraService.switchCamera();
              setState(() {});
            },
          ),
        ],
      ),
    );
  }
}
