/// 应用配置文件
/// 所有敏感配置应在此处管理

class AppConfig {
  // OpenWeatherMap API Key
  // 请在环境变量中设置 OPENWEATHER_API_KEY
  static const String apiKey = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
    defaultValue: 'YOUR_API_KEY',
  );

  // API URLs
  static const String weatherBaseUrl = 'https://api.openweathermap.org/data/2.5';

  // 应用版本
  static const String appVersion = '1.0.0';

  // 最大连拍数量
  static const int maxBurstCount = 10;

  // 最大图片数量（组图拼接）
  static const int maxCollageImages = 9;

  // 水印默认透明度
  static const double defaultWatermarkOpacity = 0.8;

  // 水印默认字体大小
  static const double defaultFontSize = 14.0;
}
