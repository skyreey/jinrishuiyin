import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_cropper/image_cropper.dart';
import 'package:image/image.dart' as img;

class PhotoEditorScreen extends StatefulWidget {
  final File imageFile;

  const PhotoEditorScreen({super.key, required this.imageFile});

  @override
  State<PhotoEditorScreen> createState() => _PhotoEditorScreenState();
}

class _PhotoEditorScreenState extends State<PhotoEditorScreen> {
  double _brightness = 0.0;
  double _contrast = 1.0;
  double _saturation = 1.0;
  double _rotation = 0.0;
  int _selectedFilter = 0;
  bool _isProcessing = false;
  Uint8List? _editedImage;

  final List<String> _filterNames = [
    'Original', 'Warm', 'Cool', 'Vintage', 'B&W', 'Sepia', 'Vivid', 'Muted'
  ];

  @override
  void initState() {
    super.initState();
    _editedImage = widget.imageFile.readAsBytesSync();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Edit Photo'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.crop),
            onPressed: _cropImage,
          ),
          IconButton(
            icon: const Icon(Icons.rotate_right),
            onPressed: _rotate90,
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveImage,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: _buildPreview(),
          ),
          _buildFilterSelector(),
          _buildAdjustmentPanel(),
        ],
      ),
    );
  }

  Widget _buildPreview() {
    return Container(
      color: Colors.black,
      child: Center(
        child: _editedImage != null
            ? Image.memory(
                _editedImage!,
                fit: BoxFit.contain,
              )
            : Image.file(
                widget.imageFile,
                fit: BoxFit.contain,
              ),
      ),
    );
  }

  Widget _buildFilterSelector() {
    return Container(
      height: 100,
      color: Colors.grey[900],
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        itemCount: _filterNames.length,
        itemBuilder: (context, index) {
          final isSelected = _selectedFilter == index;
          return GestureDetector(
            onTap: () => _applyFilter(index),
            child: Container(
              width: 70,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isSelected ? Colors.blue : Colors.transparent,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: _getFilterColor(index),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: index == 0
                        ? const Icon(Icons.image, color: Colors.white)
                        : null,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _filterNames[index],
                    style: TextStyle(
                      color: isSelected ? Colors.blue : Colors.white,
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Color _getFilterColor(int index) {
    switch (index) {
      case 1: return Colors.orange;
      case 2: return Colors.blue;
      case 3: return Colors.brown;
      case 4: return Colors.grey;
      case 5: return Colors.deepOrange;
      case 6: return Colors.purple;
      case 7: return Colors.blueGrey;
      default: return Colors.grey;
    }
  }

  Widget _buildAdjustmentPanel() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildSlider('Brightness', _brightness, -100, 100, (v) {
            setState(() => _brightness = v);
            _applyAdjustments();
          }),
          _buildSlider('Contrast', _contrast, 0.5, 2.0, (v) {
            setState(() => _contrast = v);
            _applyAdjustments();
          }),
          _buildSlider('Saturation', _saturation, 0.0, 2.0, (v) {
            setState(() => _saturation = v);
            _applyAdjustments();
          }),
        ],
      ),
    );
  }

  Widget _buildSlider(String label, double value, double min, double max, Function(double) onChanged) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(color: Colors.white)),
            Text(
              value.toStringAsFixed(1),
              style: const TextStyle(color: Colors.yellow),
            ),
          ],
        ),
        Slider(
          value: value,
          min: min,
          max: max,
          activeColor: Colors.blue,
          onChanged: onChanged,
        ),
      ],
    );
  }

  void _applyFilter(int index) {
    setState(() {
      _selectedFilter = index;
    });
    _applyAdjustments();
  }

  void _applyAdjustments() {
    if (_isProcessing) return;

    _isProcessing = true;

    Future.delayed(const Duration(milliseconds: 100), () {
      _processImage().then((bytes) {
        if (bytes != null) {
          setState(() {
            _editedImage = bytes;
          });
        }
        _isProcessing = false;
      });
    });
  }

  Future<Uint8List?> _processImage() async {
    try {
      final bytes = _editedImage ?? await widget.imageFile.readAsBytes();
      var image = img.decodeImage(bytes);
      if (image == null) return null;

      // Apply filter
      if (_selectedFilter > 0) {
        switch (_selectedFilter) {
          case 1: // Warm
            image = img.adjustColor(image, red: 1.1, green: 1.0, blue: 0.9);
            break;
          case 2: // Cool
            image = img.adjustColor(image, red: 0.9, green: 1.0, blue: 1.1);
            break;
          case 3: // Vintage
            image = img.sepia(image);
            break;
          case 4: // B&W
            image = img.grayscale(image);
            break;
          case 5: // Sepia
            image = img.sepia(image, amount: 0.8);
            break;
        }
      }

      // Apply brightness/contrast/saturation
      if (_brightness != 0 || _contrast != 1 || _saturation != 1) {
        image = img.adjustColor(
          image,
          brightness: _brightness / 100,
          contrast: _contrast,
          saturation: _saturation,
        );
      }

      // Apply rotation
      if (_rotation != 0) {
        image = img.copyRotate(image, angle: _rotation);
      }

      return Uint8List.fromList(img.encodeJpg(image, quality: 95));
    } catch (e) {
      return null;
    }
  }

  void _rotate90() {
    setState(() {
      _rotation = (_rotation + 90) % 360;
    });
    _applyAdjustments();
  }

  Future<void> _cropImage() async {
    if (_editedImage == null) return;

    final croppedFile = await ImageCropper().cropImage(
      sourcePath: widget.imageFile.path,
      uiSettings: [
        AndroidUiSettings(
          toolbarTitle: 'Crop Photo',
          toolbarColor: Colors.black,
          toolbarWidgetColor: Colors.white,
          backgroundColor: Colors.black,
        ),
      ],
    );

    if (croppedFile != null) {
      setState(() {
        _editedImage = File(croppedFile.path).readAsBytesSync();
      });
    }
  }

  Future<void> _saveImage() async {
    if (_editedImage == null) return;

    final result = await Navigator.pop(context, _editedImage);
    if (result != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Photo saved'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
