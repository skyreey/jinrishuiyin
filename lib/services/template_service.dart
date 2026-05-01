import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/watermark_template.dart';

class TemplateService {
  static const String _currentTemplateKey = 'current_template';
  static const String _templatesKey = 'watermark_templates';

  Future<WatermarkTemplate> getCurrentTemplate() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_currentTemplateKey);
    if (jsonStr == null) return WatermarkTemplate.defaultTemplate;

    try {
      return WatermarkTemplate.fromJson(json.decode(jsonStr));
    } catch (_) {
      return WatermarkTemplate.defaultTemplate;
    }
  }

  Future<void> saveCurrentTemplate(WatermarkTemplate template) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_currentTemplateKey, json.encode(template.toJson()));
  }

  Future<List<WatermarkTemplate>> getSavedTemplates() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonStr = prefs.getString(_templatesKey);
    if (jsonStr == null) return [WatermarkTemplate.defaultTemplate];

    try {
      final List<dynamic> jsonList = json.decode(jsonStr);
      return jsonList.map((e) => WatermarkTemplate.fromJson(e)).toList();
    } catch (_) {
      return [WatermarkTemplate.defaultTemplate];
    }
  }

  Future<void> saveTemplate(WatermarkTemplate template) async {
    final templates = await getSavedTemplates();
    final index = templates.indexWhere((t) => t.id == template.id);
    if (index >= 0) {
      templates[index] = template;
    } else {
      templates.add(template);
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _templatesKey,
      json.encode(templates.map((t) => t.toJson()).toList()),
    );
  }

  Future<void> deleteTemplate(String templateId) async {
    final templates = await getSavedTemplates();
    templates.removeWhere((t) => t.id == templateId);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _templatesKey,
      json.encode(templates.map((t) => t.toJson()).toList()),
    );
  }
}
