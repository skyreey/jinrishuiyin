/// 心情记录服务
/// 记录用户每日心情

import 'package:shared_preferences/shared_preferences.dart';

class MoodService {
  static const String _moodKey = 'mood_records';
  static const List<String> moodEmojis = ['😊', '😄', '😅', '🤔', '😎', '🥰', '😴', '🤒'];

  /// 获取当前心情
  static Future<MoodRecord?> getTodayMood() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateToKey(DateTime.now());
    final records = prefs.getStringList(_moodKey) ?? [];
    for (final record in records) {
      final parts = record.split('|');
      if (parts.length >= 2 && parts[0] == today) {
        return MoodRecord(
          date: DateTime.now(),
          emoji: parts[1],
          note: parts.length > 2 ? parts[2] : null,
        );
      }
    }
    return null;
  }

  /// 保存心情记录
  static Future<void> saveMood(String emoji, {String? note}) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateToKey(DateTime.now());
    final records = prefs.getStringList(_moodKey) ?? [];

    // 移除今天的旧记录
    records.removeWhere((r) => r.split('|')[0] == today);

    // 添加新记录
    final newRecord = note != null ? '$today|$emoji|$note' : '$today|$emoji';
    records.add(newRecord);

    await prefs.setStringList(_moodKey, records);
  }

  /// 获取心情历史
  static Future<List<MoodRecord>> getMoodHistory({int days = 30}) async {
    final prefs = await SharedPreferences.getInstance();
    final records = prefs.getStringList(_moodKey) ?? [];
    final results = <MoodRecord>[];

    for (int i = 0; i < days && i < records.length; i++) {
      final record = records[records.length - 1 - i];
      final parts = record.split('|');
      if (parts.length >= 2) {
        final date = _keyToDate(parts[0]);
        if (date != null) {
          results.add(MoodRecord(
            date: date,
            emoji: parts[1],
            note: parts.length > 2 ? parts[2] : null,
          ));
        }
      }
    }
    return results;
  }

  static String _dateToKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  static DateTime? _keyToDate(String key) {
    final parts = key.split('-');
    if (parts.length >= 3) {
      try {
        return DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
      } catch (e) {
        return null;
      }
    }
    return null;
  }
}

class MoodRecord {
  final DateTime date;
  final String emoji;
  final String? note;

  MoodRecord({
    required this.date,
    required this.emoji,
    this.note,
  });
}
