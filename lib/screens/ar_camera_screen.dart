import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:path_provider/path_provider.dart';
import '../core/watermark/watermark_engine.dart';
import '../models/watermark_template.dart';
import '../services/template_service.dart';

class ArCameraScreen extends StatefulWidget {
  const ArCameraScreen({super.key});

  @override
  State<ArCameraScreen> createState() => _ArCameraScreenState();
}

class _ArCameraScreenState extends State<ArCameraScreen> {
  CameraController? _controller;
  bool _isLoading = true;
  String? _errorMessage;
  WatermarkTemplate? _template;
  final TemplateService _templateService = TemplateService();

  // AR效果选项
  bool _showWatermark = true;
  bool _showGrid = false;
  bool _showFaceOutline = false;
  double _watermarkScale = 1.0;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _loadTemplate();
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      if (cameras.isEmpty) {
        setState(() => _errorMessage = '没有找到相机');
        return;
      }
      _controller = CameraController(
        cameras.first,
        ResolutionPreset.high,
        enableAudio: false,
      );
      await _controller!.initialize();
    } catch (e) {
      setState(() => _errorMessage = e.toString());
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _loadTemplate() async {
    final template = await _templateService.getCurrentTemplate();
    setState(() => _template = template);
  }

  Future<void> _takePicture() async {
    if (_controller == null || !_controller!.value.isInitialized) return;

    try {
      final image = await _controller!.takePicture();
      final bytes = await image.readAsBytes();

      // Apply watermark if enabled
      Uint8List finalBytes = bytes;
      if (_showWatermark && _template != null) {
        try {
          finalBytes = await WatermarkEngine.addWatermark(
            imageBytes: bytes,
            template: _template!,
          );
        } catch (e) {
          // If watermark fails, use original
        }
      }

      // Save the image
      final directory = await getApplicationDocumentsDirectory();
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final file = File('${directory.path}/WatermarkCamera/AR_$timestamp.jpg');
      await file.parent.create(recursive: true);
      await file.writeAsBytes(finalBytes);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('AR照片已保存: ${file.path}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('拍照失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          _buildCameraPreview(),
          _buildArOverlay(),
          _buildControls(),
        ],
      ),
    );
  }

  Widget _buildCameraPreview() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 48),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: const TextStyle(color: Colors.white),
            ),
          ],
        ),
      );
    }

    if (_controller == null || !_controller!.value.isInitialized) {
      return const SizedBox();
    }

    return Center(
      child: CameraPreview(_controller!),
    );
  }

  Widget _buildArOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        child: CustomPaint(
          painter: ArOverlayPainter(
            showGrid: _showGrid,
            showFaceOutline: _showFaceOutline,
            watermarkText: _showWatermark ? _getWatermarkText() : null,
            watermarkScale: _watermarkScale,
          ),
        ),
      ),
    );
  }

  String? _getWatermarkText() {
    if (_template == null) return null;
    final parts = <String>[];
    if (_template!.showTimestamp) {
      parts.add(DateTime.now().toString().substring(0, 19));
    }
    if (_template!.showGps) {
      parts.add('GPS位置');
    }
    return parts.isEmpty ? null : parts.join(' | ');
  }

  Widget _buildControls() {
    return SafeArea(
      child: Column(
        children: [
          _buildTopBar(),
          const Spacer(),
          _buildBottomControls(),
        ],
      ),
    );
  }

  Widget _buildTopBar() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          Row(
            children: [
              _buildToggleButton(
                icon: Icons.text_fields,
                label: '水印',
                isActive: _showWatermark,
                onTap: () => setState(() => _showWatermark = !_showWatermark),
              ),
              const SizedBox(width: 8),
              _buildToggleButton(
                icon: Icons.grid_on,
                label: '网格',
                isActive: _showGrid,
                onTap: () => setState(() => _showGrid = !_showGrid),
              ),
              const SizedBox(width: 8),
              _buildToggleButton(
                icon: Icons.face,
                label: '人脸',
                isActive: _showFaceOutline,
                onTap: () => setState(() => _showFaceOutline = !_showFaceOutline),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton({
    required IconData icon,
    required String label,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomControls() {
    return Container(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          // 水印缩放滑块
          if (_showWatermark)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  const Icon(Icons.zoom_out, color: Colors.white, size: 20),
                  Expanded(
                    child: Slider(
                      value: _watermarkScale,
                      min: 0.5,
                      max: 2.0,
                      onChanged: (v) => setState(() => _watermarkScale = v),
                    ),
                  ),
                  const Icon(Icons.zoom_in, color: Colors.white, size: 20),
                ],
              ),
            ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              // AR效果切换
              IconButton(
                icon: const Icon(Icons.auto_awesome, color: Colors.white, size: 32),
                onPressed: _showArEffects,
              ),
              // 拍照按钮
              GestureDetector(
                onTap: _takePicture,
                child: Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 4),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.camera_alt,
                      color: Colors.white,
                      size: 32,
                    ),
                  ),
                ),
              ),
              // 切换相机
              IconButton(
                icon: const Icon(Icons.flip_camera_ios, color: Colors.white, size: 32),
                onPressed: () {
                  // 切换相机逻辑
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showArEffects() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[850],
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'AR效果',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 16,
              children: [
                _buildArEffectItem(Icons.wb_sunny, '日期水印', true),
                _buildArEffectItem(Icons.location_on, '位置水印', true),
                _buildArEffectItem(Icons.thermostat, '天气水印', false),
                _buildArEffectItem(Icons.emoji_emotions, '表情水印', false),
                _buildArEffectItem(Icons.palette, '滤镜效果', false),
              ],
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildArEffectItem(IconData icon, String label, bool isEnabled) {
    return GestureDetector(
      onTap: () {},
      child: Container(
        width: 80,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isEnabled ? Colors.blue.withOpacity(0.3) : Colors.grey[800],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isEnabled ? Colors.blue : Colors.transparent,
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
}

class ArOverlayPainter extends CustomPainter {
  final bool showGrid;
  final bool showFaceOutline;
  final String? watermarkText;
  final double watermarkScale;

  ArOverlayPainter({
    required this.showGrid,
    required this.showFaceOutline,
    this.watermarkText,
    required this.watermarkScale,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.5)
      ..strokeWidth = 1;

    // 绘制网格
    if (showGrid) {
      final gridColor = Colors.white.withOpacity(0.3);
      paint.color = gridColor;

      // 横线
      for (int i = 1; i < 3; i++) {
        final y = size.height * i / 3;
        canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
      }
      // 竖线
      for (int i = 1; i < 3; i++) {
        final x = size.width * i / 3;
        canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
      }
    }

    // 绘制人脸轮廓提示
    if (showFaceOutline) {
      final centerX = size.width / 2;
      final centerY = size.height / 2 - 50;
      final facePaint = Paint()
        ..color = Colors.yellow.withOpacity(0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2;

      // 简化的人脸轮廓
      final faceRect = Rect.fromCenter(
        center: Offset(centerX, centerY),
        width: 200,
        height: 250,
      );
      canvas.drawOval(faceRect, facePaint);

      // 双眼
      final eyePaint = Paint()..color = Colors.yellow.withOpacity(0.5);
      canvas.drawCircle(Offset(centerX - 50, centerY - 30), 8, eyePaint);
      canvas.drawCircle(Offset(centerX + 50, centerY - 30), 8, eyePaint);
    }

    // 绘制水印文字
    if (watermarkText != null) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: watermarkText,
          style: TextStyle(
            color: Colors.white.withOpacity(0.8),
            fontSize: 14 * watermarkScale,
            shadows: const [
              Shadow(
                offset: Offset(1, 1),
                blurRadius: 2,
                color: Colors.black54,
              ),
            ],
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();

      // 绘制在底部
      final offset = Offset(
        (size.width - textPainter.width) / 2,
        size.height - textPainter.height - 150,
      );
      textPainter.paint(canvas, offset);
    }
  }

  @override
  bool shouldRepaint(covariant ArOverlayPainter oldDelegate) {
    return showGrid != oldDelegate.showGrid ||
        showFaceOutline != oldDelegate.showFaceOutline ||
        watermarkText != oldDelegate.watermarkText ||
        watermarkScale != oldDelegate.watermarkScale;
  }
}
