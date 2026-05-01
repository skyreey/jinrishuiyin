/// 经期记录服务
/// 记录经期周期，计算下次经期预测

import 'package:shared_preferences/shared_preferences.dart';

class PeriodService {
  static const String _periodKey = 'period_records';
  static const String _cycleDaysKey = 'period_cycle_days';
  static const String _periodDaysKey = 'period_duration_days';
  static const int _defaultCycleDays = 28;  // 默认平均周期
  static const int _defaultPeriodDays = 5;   // 默认经期天数

  /// 获取平均周期天数
  static Future<int> getCycleDays() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_cycleDaysKey) ?? _defaultCycleDays;
  }

  /// 设置平均周期天数
  static Future<void> setCycleDays(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_cycleDaysKey, days);
  }

  /// 获取经期持续天数
  static Future<int> getPeriodDays() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_periodDaysKey) ?? _defaultPeriodDays;
  }

  /// 设置经期持续天数
  static Future<void> setPeriodDays(int days) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_periodDaysKey, days);
  }

  /// 记录经期开始
  static Future<void> recordPeriodStart(DateTime date) async {
    final prefs = await SharedPreferences.getInstance();
    final key = _dateToKey(date);
    final records = prefs.getStringList(_periodKey) ?? [];

    // 避免重复记录
    if (!records.contains(key)) {
      records.add(key);
      records.sort();
      await prefs.setStringList(_periodKey, records);
    }
  }

  /// 获取经期历史
  static Future<List<DateTime>> getPeriodHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final records = prefs.getStringList(_periodKey) ?? [];
    return records.map((r) => _keyToDate(r)).whereType<DateTime>().toList();
  }

  /// 预测下次经期
  static Future<PeriodPrediction?> getPrediction() async {
    final history = await getPeriodHistory();
    if (history.isEmpty) return null;

    // 计算平均周期（使用所有历史记录）
    int cycleDays = await getCycleDays();
    if (history.length >= 2) {
      int totalDays = 0;
      int validCycles = 0;
      for (int i = 1; i < history.length; i++) {
        final daysDiff = history[i].difference(history[i - 1]).inDays;
        // 过滤异常值（周期在21-35天之间视为正常）
        if (daysDiff >= 21 && daysDiff <= 35) {
          totalDays += daysDiff;
          validCycles++;
        }
      }
      if (validCycles > 0) {
        cycleDays = totalDays ~/ validCycles;
      }
    }

    // 预测下次经期
    final lastPeriod = history.last;
    final nextPeriod = lastPeriod.add(Duration(days: cycleDays));

    // 安全期计算
    final ovulationDay = lastPeriod.add(Duration(days: cycleDays - 14));
    final safeDaysAfter = ovulationDay.add(const Duration(days: 5));

    return PeriodPrediction(
      nextPeriodDate: nextPeriod,
      daysUntilNext: nextPeriod.difference(DateTime.now()).inDays,
      cycleDays: cycleDays,
      ovulationDate: ovulationDay,
      safePeriodEnd: safeDaysAfter,
    );
  }

  /// 是否在经期中
  static Future<bool> isInPeriod() async {
    final history = await getPeriodHistory();
    if (history.isEmpty) return false;

    final today = DateTime.now();
    final lastPeriod = history.last;
    final diff = today.difference(lastPeriod).inDays;
    final periodDays = await getPeriodDays();

    return diff >= 0 && diff < periodDays;
  }

  /// 获取剩余经期天数
  static Future<int?> getRemainingPeriodDays() async {
    final history = await getPeriodHistory();
    if (history.isEmpty) return null;

    final today = DateTime.now();
    final lastPeriod = history.last;
    final diff = today.difference(lastPeriod).inDays;
    final periodDays = await getPeriodDays();

    if (diff >= 0 && diff < periodDays) {
      return periodDays - diff;
    }
    return null;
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

class PeriodPrediction {
  final DateTime nextPeriodDate;
  final int daysUntilNext;
  final int cycleDays;
  final DateTime ovulationDate;
  final DateTime safePeriodEnd;

  PeriodPrediction({
    required this.nextPeriodDate,
    required this.daysUntilNext,
    required this.cycleDays,
    required this.ovulationDate,
    required this.safePeriodEnd,
  });

  String get nextPeriodStr {
    return '${nextPeriodDate.month}/${nextPeriodDate.day}';
  }
}
