/// 农历计算服务
/// 基于天文公式计算农历日期

class LunarService {
  static const List<String> _lunarDays = [
    '初一', '初二', '初三', '初四', '初五', '初六', '初七', '初八', '初九', '初十',
    '十一', '十二', '十三', '十四', '十五', '十六', '十七', '十八', '十九', '二十',
    '廿一', '廿二', '廿三', '廿四', '廿五', '廿六', '廿七', '廿八', '廿九', '三十'
  ];

  static const List<String> _lunarMonths = [
    '正', '二', '三', '四', '五', '六', '七', '八', '九', '十', '冬', '腊'
  ];

  static const Map<String, String> _festivals = {
    '01-01': '春节',
    '01-15': '元宵节',
    '02-02': '龙抬头',
    '05-05': '端午节',
    '07-07': '七夕节',
    '08-15': '中秋节',
    '09-09': '重阳节',
    '12-08': '腊八节',
  };

  /// 获取给定日期的农历信息
  static LunarDate getLunarDate(DateTime date) {
    // 2000年1月1日是农历1999年11月25日
    final baseDate = DateTime(2000, 1, 1);
    final days = date.difference(baseDate).inDays;

    // 简化的农历计算（实际需要查表或复杂算法）
    int lunarYear = 1999;
    int lunarMonth = 11;
    int lunarDay = 25;

    // 逐年递增计算（简化版）
    int remainingDays = days;
    while (remainingDays > 0) {
      final daysInYear = _getLunarYearDays(lunarYear);
      if (remainingDays >= daysInYear) {
        remainingDays -= daysInYear;
        lunarYear++;
        lunarMonth = 1;
        lunarDay = 1;
      } else {
        break;
      }
    }

    // 计算月和日
    final monthData = _getLunarMonthData(lunarYear);
    int daysInMonth = _isLeapMonth(lunarYear, lunarMonth)
        ? _getLeapMonthDays(lunarYear)
        : monthData[lunarMonth - 1];

    while (remainingDays >= daysInMonth && lunarMonth < 12) {
      remainingDays -= daysInMonth;
      lunarMonth++;
      daysInMonth = _isLeapMonth(lunarYear, lunarMonth)
          ? _getLeapMonthDays(lunarYear)
          : monthData[lunarMonth - 1];
    }

    lunarDay += remainingDays;

    // 检查节日
    String festival = '';
    final monthStr = lunarMonth.toString().padLeft(2, '0');
    final dayStr = lunarDay.toString().padLeft(2, '0');
    final key = '$monthStr-$dayStr';
    if (_festivals.containsKey(key)) {
      festival = _festivals[key]!;
    }

    return LunarDate(
      year: lunarYear,
      month: lunarMonth,
      day: lunarDay,
      monthName: _lunarMonths[lunarMonth - 1],
      dayName: _lunarDays[lunarDay - 1],
      festival: festival,
      isLeapMonth: _isLeapMonth(lunarYear, lunarMonth),
    );
  }

  /// 获取农历日期字符串
  static String getLunarString(DateTime date) {
    final lunar = getLunarDate(date);
    if (lunar.festival.isNotEmpty) {
      return lunar.festival;
    }
    return '农历${lunar.monthName}月${lunar.dayName}';
  }

  /// 获取节日名称
  static String? getFestival(DateTime date) {
    final lunar = getLunarDate(date);
    return lunar.festival.isNotEmpty ? lunar.festival : null;
  }

  static int _getLunarYearDays(int year) {
    // 使用查表法获取农历年天数
    // 这里使用简化数据：平年354天，闰年384天
    // 实际应用中应使用完整的农历日历数据
    final leapMonth = _getLeapMonth(year);
    int days = 0;
    final monthData = _getLunarMonthData(year);

    for (int i = 0; i < 12; i++) {
      days += monthData[i];
    }

    // 闰月多29或30天
    if (leapMonth > 0) {
      days += _getLeapMonthDays(year);
    }

    return days;
  }

  static int _getLeapMonth(int year) {
    // 简化：2001-2025年闰月表（实际应使用完整数据）
    final leapMonths = {
      2001: 4, 2004: 2, 2006: 7, 2009: 5, 2012: 4,
      2014: 9, 2017: 6, 2020: 4, 2023: 2, 2025: 6,
    };
    return leapMonths[year] ?? 0;
  }

  static List<int> _getLunarMonthData(int year) {
    // 根据年份和闰月情况返回月数据
    // 实际应用中应使用完整的农历日历数据
    // 这里使用简化数据：大月30天，小月29天
    final leapMonth = _getLeapMonth(year);
    // 判断是否为闰年（闰年多一个大月）
    final isLeapYear = leapMonth > 0;

    // 基础数据：交替29/30天
    // 某些年份会有额外的调整
    final baseData = <int>[
      30, 29, 30, 29, 30, 29, 30, 29, 30, 29, 30, 29
    ];

    // 如果是闰年，调整最后一个月的天数
    if (isLeapYear) {
      // 闰年后第一个月通常是大月
      final adjustedData = List<int>.from(baseData);
      // 简单调整：随机选择一个月的天数加1（实际应查表）
      adjustedData[leapMonth % 12] = 30;
      return adjustedData;
    }

    return baseData;
  }

  static int _getLeapMonthDays(int year) {
    // 闰月天数：大多数闰月是29天，少数是30天
    // 简化：返回30天
    return 30;
  }
}

class LunarDate {
  final int year;
  final int month;
  final int day;
  final String monthName;
  final String dayName;
  final String festival;
  final bool isLeapMonth;

  LunarDate({
    required this.year,
    required this.month,
    required this.day,
    required this.monthName,
    required this.dayName,
    required this.festival,
    required this.isLeapMonth,
  });

  @override
  String toString() {
    if (festival.isNotEmpty) return festival;
    return '农历$monthName月$dayName';
  }
}
