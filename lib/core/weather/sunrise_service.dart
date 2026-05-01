/// 日出日落计算服务
/// 根据经纬度和日期计算日出日落时间

import 'dart:math' as math;

class SunriseService {
  static const double _degToRad = math.pi / 180;

  /// 计算给定日期的日出日落时间
  static SunriseSunset getSunriseSunset(
    double latitude,
    double longitude,
    DateTime date,
  ) {
    // 计算儒略日
    final julianDay = _getJulianDay(date);

    // 计算太阳升起/落下的时间
    final sunrise = _calculateSunrise(julianDay, latitude, longitude);
    final sunset = _calculateSunset(julianDay, latitude, longitude);

    // 转换为本地时间
    final sunriseTime = _julianToDateTime(julianDay, sunrise, date.timeZoneOffset);
    final sunsetTime = _julianToDateTime(julianDay, sunset, date.timeZoneOffset);

    return SunriseSunset(
      sunrise: sunriseTime,
      sunset: sunsetTime,
      sunriseStr: _formatTime(sunriseTime),
      sunsetStr: _formatTime(sunsetTime),
    );
  }

  /// 获取儒略日
  static double _getJulianDay(DateTime date) {
    final year = date.year;
    final month = date.month;
    final day = date.day;

    final a = (14 - month) ~/ 12;
    final y = year + 4800 - a;
    final m = month + 12 * a - 3;

    return day +
        (153 * m + 2) ~/ 5 +
        365 * y +
        y ~/ 4 -
        y ~/ 100 +
        y ~/ 400 -
        32045 +
        0.5;
  }

  /// 计算日出时间（小时）
  static double _calculateSunrise(double julianDay, double latitude, double longitude) {
    return _calculateSunTime(julianDay, latitude, longitude, true);
  }

  /// 计算日落时间（小时）
  static double _calculateSunset(double julianDay, double latitude, double longitude) {
    return _calculateSunTime(julianDay, latitude, longitude, false);
  }

  /// 计算太阳升起/落下的通用逻辑
  static double _calculateSunTime(
    double julianDay,
    double latitude,
    double longitude,
    bool isSunrise,
  ) {
    final n = julianDay - 2451545.0;
    final L = (280.460 + 0.9856474 * n) % 360;
    final g = (357.528 + 0.9856003 * n) % 360;
    final lambda = L + 1.915 * math.sin(g * _degToRad) + 0.020 * math.sin(2 * g * _degToRad);

    final epsilon = 23.439;
    final delta = math.asin(math.sin(epsilon * _degToRad) * math.sin(lambda * _degToRad)) / _degToRad;

    final latRad = latitude * _degToRad;
    final deltaRad = delta * _degToRad;

    final cosHourAngle = -math.tan(latRad) * math.tan(deltaRad);

    if (cosHourAngle < -1) {
      return isSunrise ? 4.0 : 20.0;
    }
    if (cosHourAngle > 1) {
      return isSunrise ? 0.0 : 24.0;
    }

    final hourAngle = math.acos(cosHourAngle) / _degToRad;
    final solarNoon = 12 - longitude / 15;
    final sunTime = isSunrise
        ? solarNoon - hourAngle / 15
        : solarNoon + hourAngle / 15;

    final eqTime = _getEquationOfTime(n);

    return sunTime + eqTime;
  }

  /// 获取时间方程（分钟）
  static double _getEquationOfTime(double n) {
    final L = (280.460 + 0.9856474 * n) % 360;
    final g = (357.528 + 0.9856003 * n) % 360;

    final epsilon = 23.439;
    final lambda = L + 1.915 * math.sin(g * _degToRad) + 0.020 * math.sin(2 * g * _degToRad);
    final lambdaRad = lambda * _degToRad;
    final epsilonRad = epsilon * _degToRad;

    final y = math.pow(math.tan(epsilonRad / 2), 2);

    final l0Rad = L * _degToRad;
    final eot = y * math.sin(2 * l0Rad) -
        2 * math.sin(g * _degToRad) +
        4 * math.sin(g * _degToRad) * y * math.sin(2 * l0Rad);

    return eot / _degToRad * 4;
  }

  /// 儒略日转换为DateTime
  static DateTime _julianToDateTime(
    double julianDay,
    double hours,
    Duration timezoneOffset,
  ) {
    final totalMinutes = (hours * 60).round();
    final utcHour = totalMinutes ~/ 60;
    final utcMinute = totalMinutes % 60;

    final dayFraction = julianDay.floor() + 0.5;
    final dayStart = DateTime.utc(
      2000,
      1,
      1,
    ).add(Duration(days: dayFraction.toInt() - 2451545));

    return dayStart
        .add(Duration(hours: utcHour, minutes: utcMinute))
        .add(timezoneOffset);
  }

  /// 格式化时间为 HH:mm
  static String _formatTime(DateTime time) {
    final hour = time.hour.toString().padLeft(2, '0');
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}

class SunriseSunset {
  final DateTime sunrise;
  final DateTime sunset;
  final String sunriseStr;
  final String sunsetStr;

  SunriseSunset({
    required this.sunrise,
    required this.sunset,
    required this.sunriseStr,
    required this.sunsetStr,
  });

  @override
  String toString() {
    return '日出 $sunriseStr 日落 $sunsetStr';
  }
}
