import 'package:flutter/material.dart';
import '../models/watermark_template.dart';
import '../services/template_service.dart';

class TemplateManagerScreen extends StatefulWidget {
  const TemplateManagerScreen({super.key});

  @override
  State<TemplateManagerScreen> createState() => _TemplateManagerScreenState();
}

class _TemplateManagerScreenState extends State<TemplateManagerScreen> {
  final TemplateService _templateService = TemplateService();
  List<WatermarkTemplate> _templates = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    final templates = await _templateService.getSavedTemplates();
    setState(() {
      _templates = templates;
      _isLoading = false;
    });
  }

  Future<void> _deleteTemplate(WatermarkTemplate template) async {
    if (template.id == 'default') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cannot delete default template')),
      );
      return;
    }

    await _templateService.deleteTemplate(template.id);
    _loadTemplates();
  }

  Future<void> _setAsCurrent(WatermarkTemplate template) async {
    await _templateService.saveCurrentTemplate(template);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${template.name} is now active')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[900],
      appBar: AppBar(
        title: const Text('Template Manager'),
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _templates.length,
              itemBuilder: (context, index) {
                final template = _templates[index];
                return _buildTemplateCard(template);
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createNewTemplate,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildTemplateCard(WatermarkTemplate template) {
    return Card(
      color: Colors.grey[850],
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  template.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (ctx) => [
                    const PopupMenuItem(
                      value: 'use',
                      child: Text('Use Template'),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    if (template.id != 'default')
                      const PopupMenuItem(
                        value: 'delete',
                        child: Text('Delete', style: TextStyle(color: Colors.red)),
                      ),
                  ],
                  onSelected: (value) {
                    switch (value) {
                      case 'use':
                        _setAsCurrent(template);
                        break;
                      case 'edit':
                        _editTemplate(template);
                        break;
                      case 'delete':
                        _deleteTemplate(template);
                        break;
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _buildChip(Icons.access_time, 'Time', template.showTimestamp),
                _buildChip(Icons.location_on, 'GPS', template.showGps),
                _buildChip(Icons.cloud, 'Weather', template.showWeather),
                _buildChip(Icons.text_fields, 'Custom', template.customText?.isNotEmpty ?? false),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.format_size, size: 16, color: Colors.grey[400]),
                const SizedBox(width: 4),
                Text(
                  'Size: ${template.fontSize.toInt()}',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
                const SizedBox(width: 16),
                Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    color: template.textColor,
                    border: Border.all(color: Colors.white),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  'Text',
                  style: TextStyle(color: Colors.grey[400], fontSize: 12),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChip(IconData icon, String label, bool enabled) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: enabled ? Colors.blue.withValues(alpha: 0.3) : Colors.grey[700],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: enabled ? Colors.blue : Colors.grey),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              color: enabled ? Colors.blue : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }

  void _createNewTemplate() {
    _showTemplateEditor(WatermarkTemplate(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: 'New Template',
    ));
  }

  void _editTemplate(WatermarkTemplate template) {
    _showTemplateEditor(template);
  }

  void _showTemplateEditor(WatermarkTemplate template) {
    final nameController = TextEditingController(text: template.name);
    final customTextController = TextEditingController(text: template.customText ?? '');
    bool showTimestamp = template.showTimestamp;
    bool showGps = template.showGps;
    bool showWeather = template.showWeather;
    double fontSize = template.fontSize;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.grey[850],
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(
            left: 16,
            right: 16,
            top: 16,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 16,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Template Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                SwitchListTile(
                  title: const Text('Show Timestamp'),
                  value: showTimestamp,
                  onChanged: (v) => setModalState(() => showTimestamp = v),
                ),
                SwitchListTile(
                  title: const Text('Show GPS'),
                  value: showGps,
                  onChanged: (v) => setModalState(() => showGps = v),
                ),
                SwitchListTile(
                  title: const Text('Show Weather'),
                  value: showWeather,
                  onChanged: (v) => setModalState(() => showWeather = v),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: customTextController,
                  decoration: const InputDecoration(
                    labelText: 'Custom Text',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Font Size: ${fontSize.toInt()}'),
                Slider(
                  value: fontSize,
                  min: 10,
                  max: 30,
                  divisions: 20,
                  onChanged: (v) => setModalState(() => fontSize = v),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      final updated = template.copyWith(
                        name: nameController.text,
                        showTimestamp: showTimestamp,
                        showGps: showGps,
                        showWeather: showWeather,
                        customText: customTextController.text,
                        fontSize: fontSize,
                      );
                      await _templateService.saveTemplate(updated);
                      if (ctx.mounted) Navigator.pop(ctx);
                      _loadTemplates();
                    },
                    child: const Text('Save Template'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
