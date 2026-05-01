import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';
import 'package:battery_plus/battery_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/camera/camera_service.dart';
import '../core/watermark/watermark_engine.dart';
import '../core/location/location_service.dart';
import '../core/weather/weather_service.dart';
import '../models/watermark_template.dart';
import '../services/template_service.dart';
import '../services/speech_service.dart';

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with WidgetsBindingObserver {
  final CameraService _cameraService = CameraService();
  final Battery _battery = Battery();
  final SpeechService _speechService = SpeechService();

  bool _isLoading = true;
  String? _errorMessage;
  bool _isCapturing = false;
  bool _isBurstMode = false;
  bool _showGrid = false;
  bool _isHDR = false;
  bool _isVoiceEnabled = false;
  bool _isBeautyEnabled = false;
  bool _isPortraitMode = false;
  bool _isSlowMo = false;
  bool _isTimeLapse = false;

  int _burstCount = 0;
  int _countdownSeconds = 0;
  Timer? _countdownTimer;
  int _batteryLevel = 100;
  BatteryState _batteryState = BatteryState.full;

  GpsData? _gpsData;
  WeatherData? _weatherData;
  WatermarkTemplate? _currentTemplate;

  StreamSubscription<BatteryState>? _batterySubscription;

  // Beauty filter values
  double _beautyLevel = 0.5;
  double _brightness = 0.0;
  double _saturation = 1.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _initializeCamera();
    _loadTemplate();
    _initBattery();
    _initSpeech();
  }

  Future<void> _initSpeech() async {
    await _speechService.initialize();
    _speechService.onResult = _onVoiceCommand;
    _speechService.onListeningStart = () {
      setState(() {});
    };
    _speechService.onListeningStop = () {
      setState(() {});
    };
  }

  void _onVoiceCommand() {
    _capturePhoto();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Voice captured!'),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 1),
      ),
    );
  }

  void _toggleVoiceCapture() async {
    if (_isVoiceEnabled) {
      await _speechService.stopListening();
    } else {
      await _speechService.startListening();
    }
    setState(() {
      _isVoiceEnabled = !_isVoiceEnabled;
    });
  }

  Future<void> _initBattery() async {
    _batteryLevel = await _battery.batteryLevel;
    _batteryState = await _battery.batteryState;
    _batterySubscription = _battery.onBatteryStateChanged.listen((state) async {
      final level = await _battery.batteryLevel;
      if (mounted) {
        setState(() {
          _batteryLevel = level;
          _batteryState = state;
        });
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _cameraService.dispose();
    } else if (state == AppLifecycleState.resumed) {
      _initializeCamera();
    }
  }

  Future<void> _loadTemplate() async {
    final templateService = TemplateService();
    final template = await templateService.getCurrentTemplate();
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _currentTemplate = template;
      _showGrid = template.showGrid;
      _isHDR = template.isHDR;
    });
  }

  Future<void> _initializeCamera() async {
    try {
      await _cameraService.initialize();
      await _fetchLocationAndWeather();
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

  Future<void> _fetchLocationAndWeather() async {
    final gps = await LocationService.getCurrentLocation();
    if (gps != null) {
      final weather = await WeatherService.getWeather(gps.latitude, gps.longitude);
      setState(() {
        _gpsData = gps;
        _weatherData = weather ?? WeatherService.getMockWeather();
      });
    }
  }

  void _toggleFlash() {
    final nextMode = _cameraService.nextFlashMode();
    _cameraService.setFlashMode(nextMode);
    setState(() {});
  }

  void _toggleGrid() {
    setState(() {
      _showGrid = !_showGrid;
    });
    if (_currentTemplate != null) {
      _templateService.saveCurrentTemplate(_currentTemplate!.copyWith(showGrid: _showGrid));
    }
  }

  void _toggleHDR() {
    setState(() {
      _isHDR = !_isHDR;
    });
    if (_currentTemplate != null) {
      _templateService.saveCurrentTemplate(_currentTemplate!.copyWith(isHDR: _isHDR));
    }
  }

  void _toggleVoice() {
    _toggleVoiceCapture();
  }

  void _toggleBeauty() {
    setState(() {
      _isBeautyEnabled = !_isBeautyEnabled;
    });
    if (_isBeautyEnabled) {
      _showBeautyPanel();
    }
  }

  void _togglePortrait() {
    setState(() {
      _isPortraitMode = !_isPortraitMode;
    });
  }

  void _startCountdown(int seconds) {
    setState(() {
      _countdownSeconds = seconds;
    });
    _countdownTimer?.cancel();
    _countdownTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _countdownSeconds--;
      });
      if (_countdownSeconds <= 0) {
        timer.cancel();
        _capturePhoto();
      }
    });
  }

  void _cancelCountdown() {
    _countdownTimer?.cancel();
    setState(() {
      _countdownSeconds = 0;
    });
  }

  void _startBurst() {
    setState(() {
      _isBurstMode = true;
      _burstCount = 0;
    });
    _captureBurst();
  }

  Future<void> _captureBurst() async {
    if (!_isBurstMode) return;

    final bytes = await _cameraService.takePicture();
    if (bytes != null) {
      await _saveImage(bytes, isBurst: true);
      setState(() {
        _burstCount++;
      });
    }

    if (_isBurstMode && _burstCount < 5) {
      Future.delayed(const Duration(milliseconds: 200), _captureBurst);
    } else {
      setState(() {
        _isBurstMode = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Burst captured: $_burstCount photos'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _capturePhoto() async {
    if (_isCapturing) return;

    setState(() {
      _isCapturing = true;
    });

    try {
      var imageBytes = await _cameraService.takePicture();
      if (imageBytes == null) throw Exception('Failed to capture image');

      final template = _currentTemplate ?? WatermarkTemplate.defaultTemplate;

      var watermarkedBytes = await WatermarkEngine.addWatermark(
        imageBytes: imageBytes,
        template: template,
        gpsData: _gpsData,
        weatherData: _weatherData,
      );

      // Apply beauty filter if enabled
      if (_isBeautyEnabled) {
        watermarkedBytes = await WatermarkEngine.applyBeautyFilter(
          watermarkedBytes,
          level: _beautyLevel,
          brightness: _brightness,
          saturation: _saturation,
        );
      }

      await _saveImage(watermarkedBytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Photo saved with watermark'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      setState(() {
        _isCapturing = false;
      });
    }
  }

  Future<void> _saveImage(Uint8List bytes, {bool isBurst = false}) async {
    final directory = await getExternalStorageDirectory();
    if (directory == null) return;

    final picturesDir = Directory('${directory.path}/WatermarkCamera');
    if (!await picturesDir.exists()) {
      await picturesDir.create(recursive: true);
    }

    final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
    final suffix = isBurst ? '_burst_$_burstCount' : '';
    final file = File('${picturesDir.path}/IMG_$timestamp$suffix.jpg');
    await file.writeAsBytes(bytes);
  }

  void _showBeautyPanel() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[850],
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Beauty Filter', style: TextStyle(color: Colors.white, fontSize: 18)),
            const SizedBox(height: 16),
            _buildBeautySlider('Beauty', _beautyLevel, (v) => setState(() => _beautyLevel = v)),
            _buildBeautySlider('Brightness', _brightness, (v) => setState(() => _brightness = v)),
            _buildBeautySlider('Saturation', _saturation, (v) => setState(() => _saturation = v)),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Apply'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBeautySlider(String label, double value, Function(double) onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white)),
            Text(value.toStringAsFixed(1), style: const TextStyle(color: Colors.yellow)),
          ],
        ),
        Slider(
          value: value,
          min: 0.0,
          max: 2.0,
          activeColor: Colors.pink,
          onChanged: onChanged,
        ),
      ],
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _countdownTimer?.cancel();
    _batterySubscription?.cancel();
    _speechService.dispose();
    _cameraService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, color: Colors.red, size: 64),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                style: const TextStyle(color: Colors.white),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _isLoading = true;
                    _errorMessage = null;
                  });
                  _initializeCamera();
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: _buildCameraPreview(),
          ),
          if (_showGrid) _buildGridOverlay(),
          if (_countdownSeconds > 0) _buildCountdownOverlay(),
          if (_isBurstMode) _buildBurstIndicator(),
          SafeArea(child: _buildTopBar()),
          _buildWatermarkPreview(),
          _buildBottomControls(),
          if (_isVoiceEnabled) _buildVoiceIndicator(),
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

  Widget _buildGridOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: GridPainter(),
        ),
      ),
    );
  }

  Widget _buildCountdownOverlay() {
    return Positioned.fill(
      child: Container(
        color: Colors.black54,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '$_countdownSeconds',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 120,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              TextButton(
                onPressed: _cancelCountdown,
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white, fontSize: 24),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBurstIndicator() {
    return Positioned(
      top: 120,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.burst_mode, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                'BURST: $_burstCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVoiceIndicator() {
    return Positioned(
      top: 120,
      left: 0,
      right: 0,
      child: Center(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.blue,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.mic, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                _speechService.isListening ? 'Listening...' : 'Voice ON',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Flash button
              _buildTopButton(
                icon: Icons.flash_on,
                label: _cameraService.getFlashModeIcon(_cameraService.flashMode),
                onTap: _toggleFlash,
              ),
              // Grid button
              _buildTopButton(
                icon: _showGrid ? Icons.grid_on : Icons.grid_off,
                label: 'GRID',
                onTap: _toggleGrid,
                isActive: _showGrid,
              ),
              // HDR button
              _buildTopButton(
                icon: Icons.hdr_on,
                label: 'HDR',
                onTap: _toggleHDR,
                isActive: _isHDR,
              ),
              // Voice button
              _buildTopButton(
                icon: Icons.mic,
                label: 'VOICE',
                onTap: _toggleVoice,
                isActive: _isVoiceEnabled,
              ),
              // Battery indicator
              _buildBatteryIndicator(),
              // Settings
              IconButton(
                icon: const Icon(Icons.settings, color: Colors.white),
                onPressed: () => Navigator.pushNamed(context, '/settings'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          // Info row: GPS + Weather + Time
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  if (_gpsData != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _gpsData!.shortAddress,
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                  const SizedBox(width: 8),
                  if (_weatherData != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.black54,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _weatherData!.displayText,
                        style: const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  DateFormat('HH:mm:ss').format(DateTime.now()),
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTopButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? Colors.yellow : Colors.white,
            size: 28,
          ),
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.yellow : Colors.white,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBatteryIndicator() {
    Color batteryColor = Colors.green;
    if (_batteryLevel <= 20) {
      batteryColor = Colors.red;
    } else if (_batteryLevel <= 50) {
      batteryColor = Colors.yellow;
    }

    IconData batteryIcon = Icons.battery_full;
    if (_batteryLevel <= 20) {
      batteryIcon = Icons.battery_alert;
    } else if (_batteryLevel <= 50) {
      batteryIcon = Icons.battery_3_bar;
    } else if (_batteryLevel <= 80) {
      batteryIcon = Icons.battery_5_bar;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.black54,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(batteryIcon, color: batteryColor, size: 20),
          const SizedBox(width: 4),
          Text(
            '$_batteryLevel%',
            style: TextStyle(color: batteryColor, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildWatermarkPreview() {
    if (_currentTemplate == null) return const SizedBox();

    return Positioned(
      right: 20,
      bottom: 150,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _currentTemplate!.bgColor.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (_currentTemplate!.showTimestamp)
              Text(
                DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now()),
                style: TextStyle(
                  color: _currentTemplate!.textColor,
                  fontSize: _currentTemplate!.fontSize,
                ),
              ),
            if (_currentTemplate!.showGps && _gpsData != null)
              Text(
                _gpsData!.shortAddress,
                style: TextStyle(
                  color: _currentTemplate!.textColor,
                  fontSize: _currentTemplate!.fontSize,
                ),
              ),
            if (_currentTemplate!.showWeather && _weatherData != null)
              Text(
                _weatherData!.displayText,
                style: TextStyle(
                  color: _currentTemplate!.textColor,
                  fontSize: _currentTemplate!.fontSize,
                ),
              ),
          ],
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
          // Gallery
          IconButton(
            icon: const Icon(Icons.photo_library, color: Colors.white, size: 32),
            onPressed: () => Navigator.pushNamed(context, '/gallery'),
          ),
          // Beauty button
          _buildFeatureButton(
            icon: Icons.face,
            label: 'BEAUTY',
            isActive: _isBeautyEnabled,
            onTap: _toggleBeauty,
          ),
          // Countdown selector
          _buildCountdownButton(),
          // Capture button
          GestureDetector(
            onTap: _isCapturing ? null : _capturePhoto,
            onLongPress: _startBurst,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: _isBurstMode ? Colors.red : Colors.white,
                  width: 4,
                ),
              ),
              child: Center(
                child: Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: _isCapturing ? Colors.grey : Colors.white,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
            ),
          ),
          // Portrait button
          _buildFeatureButton(
            icon: Icons.portrait,
            label: 'PORTRAIT',
            isActive: _isPortraitMode,
            onTap: _togglePortrait,
          ),
          // Video mode
          IconButton(
            icon: const Icon(Icons.videocam, color: Colors.white, size: 32),
            onPressed: () => Navigator.pushNamed(context, '/video'),
          ),
          // Switch camera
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

  Widget _buildFeatureButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive ? Colors.pink : Colors.white,
            size: 28,
          ),
          Text(
            label,
            style: TextStyle(
              color: isActive ? Colors.pink : Colors.white,
              fontSize: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCountdownButton() {
    return PopupMenuButton<int>(
      icon: const Icon(Icons.timer, color: Colors.white, size: 32),
      color: Colors.grey[850],
      onSelected: (value) {
        if (value == 0) {
          _capturePhoto();
        } else {
          _startCountdown(value);
        }
      },
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: 0,
          child: Row(
            children: [
              Icon(Icons.shutter_speed, color: Colors.white),
              SizedBox(width: 8),
              Text('Instant', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 3,
          child: Row(
            children: [
              Icon(Icons.timer_3, color: Colors.white),
              SizedBox(width: 8),
              Text('3 seconds', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 5,
          child: Row(
            children: [
              Icon(Icons.timer_5, color: Colors.white),
              SizedBox(width: 8),
              Text('5 seconds', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
        const PopupMenuItem(
          value: 10,
          child: Row(
            children: [
              Icon(Icons.timer, color: Colors.white),
              SizedBox(width: 8),
              Text('10 seconds', style: TextStyle(color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: 0.4)
      ..strokeWidth = 1.0;

    // Vertical lines (thirds)
    canvas.drawLine(
      Offset(size.width / 3, 0),
      Offset(size.width / 3, size.height),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 2 / 3, 0),
      Offset(size.width * 2 / 3, size.height),
      paint,
    );

    // Horizontal lines (thirds)
    canvas.drawLine(
      Offset(0, size.height / 3),
      Offset(size.width, size.height / 3),
      paint,
    );
    canvas.drawLine(
      Offset(0, size.height * 2 / 3),
      Offset(size.width, size.height * 2 / 3),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
