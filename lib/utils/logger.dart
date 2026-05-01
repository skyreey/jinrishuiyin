import 'package:flutter/foundation.dart';

/// 应用统一日志类
/// 用于调试和线上问题排查
class AppLogger {
  static bool _isDebugMode = kDebugMode;

  /// 设置调试模式
  static void setDebugMode(bool enabled) {
    _isDebugMode = enabled;
  }

  /// 调试日志（仅debug模式输出）
  static void debug(String tag, String message) {
    if (_isDebugMode) {
      _log('DEBUG', tag, message);
    }
  }

  /// 信息日志
  static void info(String tag, String message) {
    _log('INFO', tag, message);
  }

  /// 警告日志
  static void warn(String tag, String message) {
    _log('WARN', tag, message);
  }

  /// 错误日志
  static void error(String tag, String message, [Object? error, StackTrace? stackTrace]) {
    _log('ERROR', tag, message);
    if (error != null && _isDebugMode) {
      _log('ERROR', tag, 'Error: $error');
      if (stackTrace != null) {
        _log('ERROR', tag, 'StackTrace: $stackTrace');
      }
    }
  }

  /// 水印相关日志
  static void watermark(String message) {
    debug('Watermark', message);
  }

  /// 相机相关日志
  static void camera(String message) {
    debug('Camera', message);
  }

  /// 位置服务日志
  static void location(String message) {
    debug('Location', message);
  }

  /// 天气服务日志
  static void weather(String message) {
    debug('Weather', message);
  }

  static void _log(String level, String tag, String message) {
    final timestamp = DateTime.now().toIso8601String();
    if (_isDebugMode) {
      debugPrint('[$timestamp][$level][$tag] $message');
    }
  }
}
