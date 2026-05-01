class AppConstants {
  static const String appName = 'Watermark Camera';
  static const String appVersion = '1.0.0';

  // Storage
  static const String templateKey = 'watermark_templates';
  static const String currentTemplateKey = 'current_template';

  // Default values
  static const double defaultFontSize = 14.0;
  static const double minFontSize = 10.0;
  static const double maxFontSize = 30.0;

  // Image
  static const int jpegQuality = 95;
  static const String imageFormat = 'jpg';

  // Weather API
  static const String weatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
  static const int weatherTimeout = 10; // seconds

  // Location
  static const int locationTimeout = 10; // seconds
}

class RouteNames {
  static const String camera = '/';
  static const String settings = '/settings';
  static const String gallery = '/gallery';
  static const String templates = '/templates';
}
