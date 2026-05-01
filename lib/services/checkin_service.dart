/// 打卡服务
/// 记录每日打卡和连续打卡天数

import 'package:shared_preferences/shared_preferences.dart';

class CheckinService {
  static const String _checkinKey = 'checkin_records';
  static const String _streakKey = 'checkin_streak';
  static const String _noteKey = 'checkin_notes';

  /// 今日是否已打卡
  static Future<bool> isCheckedInToday() async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateToKey(DateTime.now());
    final records = prefs.getStringList(_checkinKey) ?? [];
    return records.contains(today);
  }

  /// 打卡
  static Future<void> checkin({String? note}) async {
    final prefs = await SharedPreferences.getInstance();
    final today = _dateToKey(DateTime.now());
    final records = prefs.getStringList(_checkinKey) ?? [];

    if (!records.contains(today)) {
      records.add(today);
      await prefs.setStringList(_checkinKey, records);

      // 更新连续打卡天数
      await _updateStreak();

      // 保存备注
      if (note != null && note.isNotEmpty) {
        final notes = prefs.getStringList(_noteKey) ?? [];
        notes.add('$today|$note');
        await prefs.setStringList(_noteKey, notes);
      }
    }
  }

  /// 获取连续打卡天数
  static Future<int> getStreak() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_streakKey) ?? 0;
  }

  /// 更新连续打卡天数
  static Future<void> _updateStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final records = prefs.getStringList(_checkinKey) ?? [];
    if (records.isEmpty) {
      await prefs.setInt(_streakKey, 0);
      return;
    }

    records.sort();
    int streak = 0;
    final now = DateTime.now();
    DateTime checkDate = DateTime(now.year, now.month, now.day);

    // 从今天向前计算连续天数
    for (int i = 0; i < records.length; i++) {
      final expected = _dateToKey(checkDate.subtract(Duration(days: i)));
      if (records.contains(expected)) {
        streak++;
      } else {
        break;
      }
    }

    await prefs.setInt(_streakKey, streak);
  }

  /// 获取打卡历史
  static Future<List<CheckinRecord>> getHistory({int days = 30}) async {
    final prefs = await SharedPreferences.getInstance();
    final records = prefs.getStringList(_checkinKey) ?? [];
    final notes = prefs.getStringList(_noteKey) ?? [];
    final now = DateTime.now();
    final results = <CheckinRecord>[];

    for (int i = 0; i < days; i++) {
      final date = now.subtract(Duration(days: i));
      final key = _dateToKey(date);
      if (records.contains(key)) {
        String? note;
        for (final n in notes) {
          if (n.startsWith('$key|')) {
            note = n.split('|')[1];
            break;
          }
        }
        results.add(CheckinRecord(date: date, note: note));
      }
    }
    return results;
  }

  /// 获取本周打卡统计
  static Future<Map<int, bool>> getWeekStats() async {
    final prefs = await SharedPreferences.getInstance();
    final records = prefs.getStringList(_checkinKey) ?? [];
    final now = DateTime.now();
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final stats = <int, bool>{};

    for (int i = 0; i < 7; i++) {
      final date = monday.add(Duration(days: i));
      stats[i] = records.contains(_dateToKey(date));
    }
    return stats;
  }

  static String _dateToKey(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

class CheckinRecord {
  final DateTime date;
  final String? note;

  CheckinRecord({required this.date, this.note});
}
