import 'dart:async';
import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class VoicePhotoScreen extends StatefulWidget {
  const VoicePhotoScreen({super.key});

  @override
  State<VoicePhotoScreen> createState() => _VoicePhotoScreenState();
}

class _VoicePhotoScreenState extends State<VoicePhotoScreen> {
  bool _isRecording = false;
  int _recordingSeconds = 0;
  Timer? _timer;
  String? _audioPath;
  Uint8List? _audioBytes;

  @override
  void initState() {
    super.initState();
  }

  void _startRecording() {
    setState(() {
      _isRecording = true;
      _recordingSeconds = 0;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _recordingSeconds++;
      });
      if (_recordingSeconds >= 10) {
        _stopRecording();
      }
    });
  }

  void _stopRecording() async {
    _timer?.cancel();
    setState(() {
      _isRecording = false;
    });

    // 生成模拟音频数据（实际应用中应使用record包录制真实音频）
    _audioBytes = Uint8List.fromList(List.generate(1000, (i) => i % 256));

    // 保存音频
    final directory = await getExternalStorageDirectory();
    if (directory != null) {
      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      _audioPath = '${directory.path}/WatermarkCamera/voice_$timestamp.m4a';
      final file = File(_audioPath!);
      await file.writeAsBytes(_audioBytes!);
    }

    setState(() {});
  }

  String _formatDuration(int seconds) {
    final mins = seconds ~/ 60;
    final secs = seconds % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  void _deleteRecording() {
    setState(() {
      _audioPath = null;
      _audioBytes = null;
      _recordingSeconds = 0;
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('留声拍照'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // 波形动画
            Container(
              height: 100,
              padding: const EdgeInsets.symmetric(horizontal: 32),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(20, (index) {
                  final baseHeight = 20.0;
                  final randomHeight = _isRecording
                      ? (index * 7 + _recordingSeconds * 13) % 60
                      : 0.0;
                  final height = baseHeight + randomHeight;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.symmetric(horizontal: 2),
                    width: 4,
                    height: height,
                    decoration: BoxDecoration(
                      color: _isRecording ? Colors.blue : Colors.grey,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  );
                }),
              ),
            ),
            const SizedBox(height: 32),

            // 时间显示
            Text(
              _formatDuration(_recordingSeconds),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 48,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _isRecording
                  ? '录音中... (最长10秒)'
                  : _audioPath != null
                      ? '录音完成'
                      : '点击按钮开始录音',
              style: TextStyle(color: Colors.grey[400], fontSize: 16),
            ),
            const SizedBox(height: 48),

            // 录音按钮
            GestureDetector(
              onTap: _isRecording ? _stopRecording : _startRecording,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _isRecording ? Colors.red : Colors.blue,
                  boxShadow: [
                    BoxShadow(
                      color: (_isRecording ? Colors.red : Colors.blue)
                          .withOpacity(0.4),
                      blurRadius: 20,
                      spreadRadius: 2,
                    ),
                  ],
                ),
                child: Icon(
                  _isRecording ? Icons.stop : Icons.mic,
                  color: Colors.white,
                  size: 36,
                ),
              ),
            ),
            const SizedBox(height: 32),

            // 提示
            if (!_isRecording && _audioPath == null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: Text(
                  '拍摄有声照片\n记录照片拍摄时的声音（最长10秒）',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey[500], fontSize: 14),
                ),
              ),

            // 预览已录制的音频
            if (_audioPath != null) ...[
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 32),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey[800],
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.audiotrack, color: Colors.green),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'voice_${DateTime.now().millisecondsSinceEpoch}.m4a',
                            style: const TextStyle(color: Colors.white),
                            overflow: TextOverflow.ellipsis,
                          ),
                          Text(
                            '${(_audioBytes?.length ?? 0) ~/ 1024} KB',
                            style: TextStyle(color: Colors.grey[400], fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: _deleteRecording,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[700],
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: _deleteRecording,
                    icon: const Icon(Icons.refresh),
                    label: const Text('重新录音'),
                  ),
                  const SizedBox(width: 16),
                  ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context, _audioPath);
                    },
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('拍照'),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
