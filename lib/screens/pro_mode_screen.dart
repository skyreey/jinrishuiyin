import 'package:flutter/material.dart';
import 'package:camera/camera.dart';

class ProModeScreen extends StatefulWidget {
  final CameraController controller;

  const ProModeScreen({super.key, required this.controller});

  @override
  State<ProModeScreen> createState() => _ProModeScreenState();
}

class _ProModeScreenState extends State<ProModeScreen> {
  double _iso = 100;
  double _shutterSpeed = 1 / 125;
  double _focusDistance = 0.0;
  double _whiteBalance = 5000;
  bool _isAutoWB = true;

  final List<double> _isoValues = [100, 200, 400, 800, 1600, 3200, 6400];
  final List<double> _shutterValues = [
    1 / 1000, 1 / 500, 1 / 250, 1 / 125, 1 / 60, 1 / 30, 1 / 15
  ];
  final List<int> _wbValues = [2700, 4000, 5000, 5500, 6500, 8000];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black87,
      appBar: AppBar(
        title: const Text('Pro Mode'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildLivePreview(),
          ),
          _buildControlPanel(),
        ],
      ),
    );
  }

  Widget _buildLivePreview() {
    return Container(
      color: Colors.black,
      child: Center(
        child: widget.controller.buildPreview(),
      ),
    );
  }

  Widget _buildControlPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildISOControl(),
          const SizedBox(height: 16),
          _buildShutterControl(),
          const SizedBox(height: 16),
          _buildFocusControl(),
          const SizedBox(height: 16),
          _buildWBControl(),
          const SizedBox(height: 16),
          _buildCaptureButton(),
        ],
      ),
    );
  }

  Widget _buildISOControl() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('ISO', style: TextStyle(color: Colors.white)),
            Text(
              _iso.toInt().toString(),
              style: const TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Slider(
          value: _isoValues.indexOf(_iso).toDouble(),
          min: 0,
          max: (_isoValues.length - 1).toDouble(),
          divisions: _isoValues.length - 1,
          activeColor: Colors.yellow,
          onChanged: (value) {
            setState(() {
              _iso = _isoValues[value.toInt()];
            });
            _applySettings();
          },
        ),
      ],
    );
  }

  Widget _buildShutterControl() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Shutter', style: TextStyle(color: Colors.white)),
            Text(
              '1/${(1 / _shutterSpeed).round()}',
              style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Slider(
          value: _shutterValues.indexOf(_shutterSpeed).toDouble(),
          min: 0,
          max: (_shutterValues.length - 1).toDouble(),
          divisions: _shutterValues.length - 1,
          activeColor: Colors.orange,
          onChanged: (value) {
            setState(() {
              _shutterSpeed = _shutterValues[value.toInt()];
            });
            _applySettings();
          },
        ),
      ],
    );
  }

  Widget _buildFocusControl() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Focus', style: TextStyle(color: Colors.white)),
            Text(
              _focusDistance == 0.0 ? 'Auto' : '${(_focusDistance * 100).toInt()}cm',
              style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        Slider(
          value: _focusDistance,
          min: 0.0,
          max: 1.0,
          activeColor: Colors.green,
          onChanged: (value) {
            setState(() {
              _focusDistance = value;
            });
            _applyFocus();
          },
        ),
      ],
    );
  }

  Widget _buildWBControl() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('White Balance', style: TextStyle(color: Colors.white)),
            Row(
              children: [
                Switch(
                  value: _isAutoWB,
                  activeColor: Colors.blue,
                  onChanged: (value) {
                    setState(() {
                      _isAutoWB = value;
                    });
                  },
                ),
                Text(
                  _isAutoWB ? 'Auto' : '${_whiteBalance}K',
                  style: const TextStyle(color: Colors.blue, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
        ),
        if (!_isAutoWB)
          Slider(
            value: _wbValues.indexOf(_whiteBalance).toDouble(),
            min: 0,
            max: (_wbValues.length - 1).toDouble(),
            divisions: _wbValues.length - 1,
            activeColor: Colors.blue,
            onChanged: (value) {
              setState(() {
                _whiteBalance = _wbValues[value.toInt()];
              });
              _applySettings();
            },
          ),
      ],
    );
  }

  Widget _buildCaptureButton() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 32),
          onPressed: () => Navigator.pop(context),
        ),
        GestureDetector(
          onTap: _capturePhoto,
          child: Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: Center(
              child: Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
              ),
            ),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.refresh, color: Colors.white, size: 32),
          onPressed: _resetToAuto,
        ),
      ],
    );
  }

  void _applySettings() {
    // Note: Direct ISO/shutter control requires platform-specific implementation
    // The camera package has limited exposure control
  }

  void _applyFocus() {
    // Focus control requires platform-specific implementation
  }

  void _resetToAuto() {
    setState(() {
      _iso = 100;
      _shutterSpeed = 1 / 125;
      _focusDistance = 0.0;
      _isAutoWB = true;
    });
  }

  void _capturePhoto() {
    Navigator.pop(context, true);
  }
}
