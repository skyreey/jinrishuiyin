import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:intl/intl.dart';

class CollageScreen extends StatefulWidget {
  const CollageScreen({super.key});

  @override
  State<CollageScreen> createState() => _CollageScreenState();
}

class _CollageScreenState extends State<CollageScreen> {
  final List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();
  int _templateIndex = 0;

  final List<CollageTemplate> _templates = [
    CollageTemplate(name: '2宫格', rows: 1, cols: 2),
    CollageTemplate(name: '2宫格', rows: 2, cols: 1),
    CollageTemplate(name: '3宫格', rows: 1, cols: 3),
    CollageTemplate(name: '3宫格', rows: 3, cols: 1),
    CollageTemplate(name: '4宫格', rows: 2, cols: 2),
    CollageTemplate(name: '6宫格', rows: 2, cols: 3),
    CollageTemplate(name: '9宫格', rows: 3, cols: 3),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('组图拼接'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        actions: [
          if (_selectedImages.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => setState(() => _selectedImages.clear()),
            ),
        ],
      ),
      body: Column(
        children: [
          _buildTemplateSelector(),
          Expanded(child: _buildPreview()),
          _buildActions(),
        ],
      ),
    );
  }

  Widget _buildTemplateSelector() {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        itemCount: _templates.length,
        itemBuilder: (context, index) {
          final template = _templates[index];
          final isSelected = _templateIndex == index;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(template.name),
              selected: isSelected,
              onSelected: (selected) {
                if (selected) setState(() => _templateIndex = index);
              },
              selectedColor: Colors.blue,
              backgroundColor: Colors.grey[800],
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.grey[400],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPreview() {
    if (_selectedImages.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.add_photo_alternate, size: 64, color: Colors.grey[600]),
            const SizedBox(height: 16),
            Text(
              '点击下方添加图片',
              style: TextStyle(color: Colors.grey[400], fontSize: 16),
            ),
          ],
        ),
      );
    }

    final template = _templates[_templateIndex];
    return Padding(
      padding: const EdgeInsets.all(16),
      child: _buildCollagePreview(template),
    );
  }

  Widget _buildCollagePreview(CollageTemplate template) {
    final cells = <Widget>[];
    final count = template.rows * template.cols;

    for (int i = 0; i < count; i++) {
      if (i < _selectedImages.length) {
        cells.add(ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: Image.file(
            _selectedImages[i],
            fit: BoxFit.cover,
          ),
        ));
      } else {
        cells.add(Container(
          decoration: BoxDecoration(
            color: Colors.grey[800],
            borderRadius: BorderRadius.circular(4),
            border: Border.all(color: Colors.grey[600]!, width: 2),
          ),
          child: const Center(
            child: Icon(Icons.add, color: Colors.grey),
          ),
        ));
      }
    }

    return GridView.count(
      crossAxisCount: template.cols,
      mainAxisSpacing: 4,
      crossAxisSpacing: 4,
      children: cells,
    );
  }

  Widget _buildActions() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: _selectedImages.length < 9 ? _pickImage : null,
            icon: const Icon(Icons.add_photo_alternate),
            label: Text('添加图片 (${_selectedImages.length}/9)'),
          ),
          const SizedBox(height: 8),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green,
              minimumSize: const Size(double.infinity, 48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: _selectedImages.length >= 2 ? _saveCollage : null,
            icon: const Icon(Icons.save),
            label: const Text('保存组图'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
      if (image != null && _selectedImages.length < 9) {
        setState(() {
          _selectedImages.add(File(image.path));
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('选择图片失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// 根据图片尺寸自适应计算每个格子的尺寸
  int _calculateCellSize(List<img.Image> images, int cols, int rows) {
    if (images.isEmpty) return 400;

    // 计算平均图片尺寸
    int totalWidth = 0;
    int totalHeight = 0;
    for (final image in images) {
      totalWidth += image.width;
      totalHeight += image.height;
    }

    final avgWidth = totalWidth ~/ images.length;
    final avgHeight = totalHeight ~/ images.length;

    // 根据平均图片尺寸计算合适的格子大小
    // 限制最大和最小尺寸
    const maxCellSize = 600;
    const minCellSize = 200;

    int cellSize = (avgWidth < avgHeight) ? avgWidth : avgHeight;
    cellSize = cellSize.clamp(minCellSize, maxCellSize);

    return cellSize;
  }

  /// 处理图片方向（根据EXIF信息）
  img.Image _processImageOrientation(img.Image source) {
    if (source.exif.hasExif && source.exif.data != null) {
      final orientation = source.exif.imageIfd['Orientation'];
      if (orientation != null) {
        switch (orientation) {
          case 2:
            return img.flipHorizontal(source);
          case 3:
            return img.copyRotate(source, angle: 180);
          case 4:
            return img.flipVertical(source);
          case 5:
            return img.flipHorizontal(img.copyRotate(source, angle: 90));
          case 6:
            return img.copyRotate(source, angle: 90);
          case 7:
            return img.flipHorizontal(img.copyRotate(source, angle: -90));
          case 8:
            return img.copyRotate(source, angle: -90);
        }
      }
    }
    return source;
  }

  Future<void> _saveCollage() async {
    if (_selectedImages.length < 2) return;

    final template = _templates[_templateIndex];
    final templateCells = template.rows * template.cols;

    try {
      // 读取并处理所有图片
      final images = <img.Image>[];
      for (int i = 0; i < templateCells && i < _selectedImages.length; i++) {
        final bytes = await _selectedImages[i].readAsBytes();
        final decoded = img.decodeImage(bytes);
        if (decoded != null) {
          // 处理图片方向
          final processed = _processImageOrientation(decoded);
          images.add(processed);
        }
      }

      if (images.isEmpty) {
        throw Exception('没有可用的图片');
      }

      // 自适应计算格子尺寸
      final cellSize = _calculateCellSize(images, template.cols, template.rows);
      final collageWidth = cellSize * template.cols;
      final collageHeight = cellSize * template.rows;

      // 创建空白拼图
      final collage = img.Image(width: collageWidth, height: collageHeight);
      img.fill(collage, color: img.ColorRgb8(30, 30, 30));

      // 拼接图片
      for (int i = 0; i < images.length; i++) {
        final row = i ~/ template.cols;
        final col = i % template.cols;
        // 裁剪为正方形后缩放
        final squareImage = _cropToSquare(images[i]);
        final resized = img.copyResize(squareImage, width: cellSize, height: cellSize);
        img.compositeImage(collage, resized, dstX: col * cellSize, dstY: row * cellSize);
      }

      // 保存
      final directory = await getExternalStorageDirectory();
      if (directory == null) return;

      final timestamp = DateFormat('yyyyMMdd_HHmmss').format(DateTime.now());
      final picturesDir = Directory('${directory.path}/WatermarkCamera');
      if (!await picturesDir.exists()) {
        await picturesDir.create(recursive: true);
      }

      final file = File('${picturesDir.path}/Collage_$timestamp.jpg');
      await file.writeAsBytes(img.encodeJpg(collage, quality: 90));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('组图已保存: ${file.path}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('保存失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// 将图片裁剪为正方形（从中心裁剪）
  img.Image _cropToSquare(img.Image source) {
    final minDim = source.width < source.height ? source.width : source.height;
    final x = (source.width - minDim) ~/ 2;
    final y = (source.height - minDim) ~/ 2;
    return img.copyCrop(source, x: x, y: y, width: minDim, height: minDim);
  }
}

class CollageTemplate {
  final String name;
  final int rows;
  final int cols;

  CollageTemplate({required this.name, required this.rows, required this.cols});
}
