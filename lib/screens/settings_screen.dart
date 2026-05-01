import 'package:flutter/material.dart';
import '../models/watermark_template.dart';
import '../services/template_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TemplateService _templateService = TemplateService();
  WatermarkTemplate? _currentTemplate;

  final List<String> _fontFamilies = [
    'Roboto',
    'Arial',
    'serif',
    'monospace',
    'cursive',
  ];

  final List<String> _stickerEmojis = [
    '',
    '❤️',
    '⭐',
    '🔥',
    '💯',
    '✨',
    '🎉',
    '📸',
  ];

  @override
  void initState() {
    super.initState();
    _loadTemplate();
  }

  Future<void> _loadTemplate() async {
    final template = await _templateService.getCurrentTemplate();
    setState(() {
      _currentTemplate = template;
    });
  }

  Future<void> _saveTemplate(WatermarkTemplate template) async {
    await _templateService.saveCurrentTemplate(template);
    setState(() {
      _currentTemplate = template;
    });
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Template saved'), backgroundColor: Colors.green),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.grey[900],
      body: _currentTemplate == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSection(
                  'Template Management',
                  [
                    ListTile(
                      leading: const Icon(Icons.dashboard_customize),
                      title: const Text('Manage Templates'),
                      subtitle: const Text('Create and edit watermark templates'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.pushNamed(context, '/templates'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSection(
                  'Watermark Elements',
                  [
                    SwitchListTile(
                      title: const Text('Timestamp'),
                      subtitle: const Text('Show date and time'),
                      value: _currentTemplate!.showTimestamp,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showTimestamp: v)),
                    ),
                    SwitchListTile(
                      title: const Text('GPS Location'),
                      subtitle: const Text('Show current location'),
                      value: _currentTemplate!.showGps,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showGps: v)),
                    ),
                    SwitchListTile(
                      title: const Text('Weather'),
                      subtitle: const Text('Show weather info'),
                      value: _currentTemplate!.showWeather,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showWeather: v)),
                    ),
                    SwitchListTile(
                      title: const Text('Lunar Calendar'),
                      subtitle: const Text('Show lunar date'),
                      value: _currentTemplate!.showLunar,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showLunar: v)),
                    ),
                    SwitchListTile(
                      title: const Text('Sunrise/Sunset'),
                      subtitle: const Text('Show sunrise and sunset time'),
                      value: _currentTemplate!.showSunrise,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showSunrise: v)),
                    ),
                    SwitchListTile(
                      title: const Text('Feels Like Temperature'),
                      subtitle: const Text('Show apparent temperature'),
                      value: _currentTemplate!.showFeelsLike,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showFeelsLike: v)),
                    ),
                    SwitchListTile(
                      title: const Text('Humidity'),
                      subtitle: const Text('Show humidity'),
                      value: _currentTemplate!.showHumidity,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showHumidity: v)),
                    ),
                    SwitchListTile(
                      title: const Text('Wind Speed'),
                      subtitle: const Text('Show wind speed'),
                      value: _currentTemplate!.showWindSpeed,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showWindSpeed: v)),
                    ),
                    SwitchListTile(
                      title: const Text('Altitude'),
                      subtitle: const Text('Show altitude'),
                      value: _currentTemplate!.showAltitude,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showAltitude: v)),
                    ),
                    SwitchListTile(
                      title: const Text('Mood'),
                      subtitle: const Text('Show mood emoji'),
                      value: _currentTemplate!.showMood,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showMood: v)),
                    ),
                    if (_currentTemplate!.showMood)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: Wrap(
                          spacing: 8,
                          children: [
                            '😊', '😄', '😅', '🤔', '😎', '🥰', '😴', '🤒'
                          ].map((emoji) {
                            final isSelected = _currentTemplate!.moodEmoji == emoji;
                            return GestureDetector(
                              onTap: () => _saveTemplate(_currentTemplate!.copyWith(moodEmoji: emoji)),
                              child: Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: isSelected ? Colors.blue : Colors.transparent,
                                    width: 2,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(emoji, style: const TextStyle(fontSize: 20)),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    SwitchListTile(
                      title: const Text('Period Tracker'),
                      subtitle: const Text('Show period status'),
                      value: _currentTemplate!.showPeriod,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showPeriod: v)),
                    ),
                    SwitchListTile(
                      title: const Text('Daily Quote'),
                      subtitle: const Text('Show daily quote'),
                      value: _currentTemplate!.showQuote,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showQuote: v)),
                    ),
                    SwitchListTile(
                      title: const Text('Check-in'),
                      subtitle: const Text('Show check-in status'),
                      value: _currentTemplate!.showCheckin,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showCheckin: v)),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSection(
                  'Custom Text',
                  [
                    _buildMultiLineTextField(),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSection(
                  'Watermark Style',
                  [
                    ListTile(
                      title: const Text('Font Size'),
                      subtitle: Slider(
                        value: _currentTemplate!.fontSize,
                        min: 10,
                        max: 30,
                        divisions: 20,
                        label: _currentTemplate!.fontSize.round().toString(),
                        onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(fontSize: v)),
                      ),
                    ),
                    ListTile(
                      title: const Text('Font Family'),
                      trailing: DropdownButton<String>(
                        value: _currentTemplate!.fontFamily,
                        dropdownColor: Colors.grey[800],
                        items: _fontFamilies.map((f) => DropdownMenuItem(
                          value: f,
                          child: Text(f, style: TextStyle(fontFamily: f)),
                        )).toList(),
                        onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(fontFamily: v)),
                      ),
                    ),
                    ListTile(
                      title: const Text('Text Color'),
                      trailing: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _currentTemplate!.textColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white),
                        ),
                      ),
                      onTap: () => _showColorPicker(isText: true),
                    ),
                    ListTile(
                      title: const Text('Background Color'),
                      trailing: Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: _currentTemplate!.bgColor,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: Colors.white),
                        ),
                      ),
                      onTap: () => _showColorPicker(isText: false),
                    ),
                    ListTile(
                      title: const Text('Opacity'),
                      subtitle: Slider(
                        value: _currentTemplate!.watermarkOpacity,
                        min: 0.1,
                        max: 1.0,
                        divisions: 9,
                        label: '${(_currentTemplate!.watermarkOpacity * 100).round()}%',
                        onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(watermarkOpacity: v)),
                      ),
                    ),
                    ListTile(
                      title: const Text('Rotation'),
                      subtitle: Slider(
                        value: _currentTemplate!.rotation,
                        min: -180,
                        max: 180,
                        divisions: 72,
                        label: '${_currentTemplate!.rotation.round()}°',
                        onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(rotation: v)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSection(
                  'Multi-Position',
                  [
                    SwitchListTile(
                      title: const Text('Enable Multi-Position'),
                      subtitle: const Text('Show watermark at multiple locations'),
                      value: _currentTemplate!.multiPositions.isNotEmpty,
                      onChanged: (v) {
                        if (v) {
                          _saveTemplate(_currentTemplate!.copyWith(
                            multiPositions: [Alignment.bottomRight, Alignment.topLeft],
                          ));
                        } else {
                          _saveTemplate(_currentTemplate!.copyWith(multiPositions: []));
                        }
                      },
                    ),
                    if (_currentTemplate!.multiPositions.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Wrap(
                          children: [
                            _buildPositionButton(Alignment.topLeft, 'TL'),
                            _buildPositionButton(Alignment.topCenter, 'TC'),
                            _buildPositionButton(Alignment.topRight, 'TR'),
                            _buildPositionButton(Alignment.centerLeft, 'CL'),
                            _buildPositionButton(Alignment.center, 'C'),
                            _buildPositionButton(Alignment.centerRight, 'CR'),
                            _buildPositionButton(Alignment.bottomLeft, 'BL'),
                            _buildPositionButton(Alignment.bottomCenter, 'BC'),
                            _buildPositionButton(Alignment.bottomRight, 'BR'),
                          ],
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSection(
                  'Logo & QR Code',
                  [
                    ListTile(
                      title: const Text('Logo Path'),
                      subtitle: Text(
                        _currentTemplate!.logoPath ?? 'Not set',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showLogoDialog(),
                      ),
                    ),
                    ListTile(
                      title: const Text('QR Code Data'),
                      subtitle: Text(
                        _currentTemplate!.qrCode ?? 'Not set',
                        style: TextStyle(color: Colors.grey[400]),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showQRDialog(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSection(
                  'Sticker',
                  [
                    ListTile(
                      title: const Text('Sticker Emoji'),
                      trailing: Wrap(
                        spacing: 8,
                        children: _stickerEmojis.map((emoji) {
                          final isSelected = _currentTemplate!.stickerEmoji == emoji;
                          return GestureDetector(
                            onTap: () => _saveTemplate(_currentTemplate!.copyWith(stickerEmoji: emoji)),
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: isSelected ? Colors.blue : Colors.transparent,
                                  width: 2,
                                ),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Center(
                                child: Text(
                                  emoji.isEmpty ? 'X' : emoji,
                                  style: const TextStyle(fontSize: 20),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildSection(
                  'Camera Settings',
                  [
                    SwitchListTile(
                      title: const Text('Grid Overlay'),
                      subtitle: const Text('Show composition grid'),
                      value: _currentTemplate!.showGrid,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(showGrid: v)),
                    ),
                    SwitchListTile(
                      title: const Text('HDR Mode'),
                      subtitle: const Text('High dynamic range'),
                      value: _currentTemplate!.isHDR,
                      onChanged: (v) => _saveTemplate(_currentTemplate!.copyWith(isHDR: v)),
                    ),
                  ],
                ),
              ],
            ),
    );
  }

  Widget _buildMultiLineTextField() {
    final lines = _currentTemplate!.customLines;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(8),
          child: Text(
            'Custom Lines (${lines.length})',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        ...lines.asMap().entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Line ${entry.key + 1}',
                      border: const OutlineInputBorder(),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    ),
                    controller: TextEditingController(text: entry.value),
                    onSubmitted: (v) {
                      final newLines = List<String>.from(lines);
                      newLines[entry.key] = v;
                      _saveTemplate(_currentTemplate!.copyWith(customLines: newLines));
                    },
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.remove_circle, color: Colors.red),
                  onPressed: () {
                    final newLines = List<String>.from(lines)..removeAt(entry.key);
                    _saveTemplate(_currentTemplate!.copyWith(customLines: newLines));
                  },
                ),
              ],
            ),
          );
        }),
        Padding(
          padding: const EdgeInsets.all(8),
          child: TextButton.icon(
            onPressed: () {
              final newLines = List<String>.from(lines)..add('');
              _saveTemplate(_currentTemplate!.copyWith(customLines: newLines));
            },
            icon: const Icon(Icons.add),
            label: const Text('Add Line'),
          ),
        ),
      ],
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    return Card(
      color: Colors.grey[850],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          ...children,
        ],
      ),
    );
  }

  Widget _buildPositionButton(Alignment align, String label) {
    final isSelected = _currentTemplate!.multiPositions.contains(align);
    return Padding(
      padding: const EdgeInsets.all(4),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: isSelected ? Colors.blue : Colors.grey[700],
        ),
        onPressed: () {
          final positions = List<Alignment>.from(_currentTemplate!.multiPositions);
          if (isSelected) {
            positions.remove(align);
          } else {
            positions.add(align);
          }
          _saveTemplate(_currentTemplate!.copyWith(multiPositions: positions));
        },
        child: Text(label),
      ),
    );
  }

  void _showColorPicker({required bool isText}) {
    final colors = [
      Colors.white,
      Colors.black,
      Colors.red,
      Colors.blue,
      Colors.green,
      Colors.yellow,
      Colors.orange,
      Colors.purple,
    ];

    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isText ? 'Select Text Color' : 'Select Background Color'),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: colors.map((c) {
                return GestureDetector(
                  onTap: () {
                    if (isText) {
                      _saveTemplate(_currentTemplate!.copyWith(textColor: c));
                    } else {
                      _saveTemplate(_currentTemplate!.copyWith(bgColor: c));
                    }
                    Navigator.pop(ctx);
                  },
                  child: Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: c,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogoDialog() {
    final controller = TextEditingController(text: _currentTemplate!.logoPath ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Logo Path'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: '/path/to/logo.png',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _saveTemplate(_currentTemplate!.copyWith(
                logoPath: controller.text.isEmpty ? null : controller.text,
              ));
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showQRDialog() {
    final controller = TextEditingController(text: _currentTemplate!.qrCode ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('QR Code Data'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            hintText: 'https://example.com',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              _saveTemplate(_currentTemplate!.copyWith(
                qrCode: controller.text.isEmpty ? null : controller.text,
              ));
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
