import 'dart:ui';
import 'package:flutter/material.dart' show Alignment;

enum WatermarkType {
  timestamp,
  gps,
  weather,
  custom,
}

class WatermarkTemplate {
  final String id;
  final String name;
  final bool showTimestamp;
  final bool showGps;
  final bool showWeather;
  final List<String> customLines;
  final double fontSize;
  final Color textColor;
  final Color bgColor;
  final double opacity;
  final Alignment position;
  final List<WatermarkElement> elements;
  final bool showGrid;
  final bool isHDR;
  final List<Alignment> multiPositions;
  final double watermarkOpacity;
  final String? logoPath;
  final String? qrCode;
  final String? stickerEmoji;
  final String fontFamily;
  final double rotation;

  // 新增：水印信息增强
  final bool showLunar;           // 农历
  final bool showSunrise;        // 日出日落
  final bool showFeelsLike;      // 体感温度
  final bool showHumidity;        // 湿度
  final bool showWindSpeed;       // 风速
  final bool showAltitude;        // 海拔
  final bool showMood;           // 心情
  final bool showPeriod;          // 经期
  final bool showQuote;           // 每日一言
  final bool showCheckin;         // 打卡
  final String? moodEmoji;        // 心情emoji
  final String? checkinNote;      // 打卡备注
  final String templateStyle;     // 模板风格

  WatermarkTemplate({
    required this.id,
    required this.name,
    this.showTimestamp = true,
    this.showGps = true,
    this.showWeather = false,
    this.customLines = const [],
    this.fontSize = 16.0,
    this.textColor = const Color(0xFFFFFFFF),
    this.bgColor = const Color(0x80000000),
    this.opacity = 1.0,
    this.position = Alignment.bottomRight,
    this.elements = const [],
    this.showGrid = false,
    this.isHDR = false,
    this.multiPositions = const [],
    this.watermarkOpacity = 0.8,
    this.logoPath,
    this.qrCode,
    this.stickerEmoji,
    this.fontFamily = 'Roboto',
    this.rotation = 0.0,
    // 新增字段初始化
    this.showLunar = false,
    this.showSunrise = false,
    this.showFeelsLike = false,
    this.showHumidity = false,
    this.showWindSpeed = false,
    this.showAltitude = false,
    this.showMood = false,
    this.showPeriod = false,
    this.showQuote = false,
    this.showCheckin = false,
    this.moodEmoji,
    this.checkinNote,
    this.templateStyle = 'simple',
  });

  WatermarkTemplate copyWith({
    String? id,
    String? name,
    bool? showTimestamp,
    bool? showGps,
    bool? showWeather,
    List<String>? customLines,
    double? fontSize,
    Color? textColor,
    Color? bgColor,
    double? opacity,
    Alignment? position,
    List<WatermarkElement>? elements,
    bool? showGrid,
    bool? isHDR,
    List<Alignment>? multiPositions,
    double? watermarkOpacity,
    String? logoPath,
    String? qrCode,
    String? stickerEmoji,
    String? fontFamily,
    double? rotation,
    // 新增字段
    bool? showLunar,
    bool? showSunrise,
    bool? showFeelsLike,
    bool? showHumidity,
    bool? showWindSpeed,
    bool? showAltitude,
    bool? showMood,
    bool? showPeriod,
    bool? showQuote,
    bool? showCheckin,
    String? moodEmoji,
    String? checkinNote,
    String? templateStyle,
  }) {
    return WatermarkTemplate(
      id: id ?? this.id,
      name: name ?? this.name,
      showTimestamp: showTimestamp ?? this.showTimestamp,
      showGps: showGps ?? this.showGps,
      showWeather: showWeather ?? this.showWeather,
      customLines: customLines ?? this.customLines,
      fontSize: fontSize ?? this.fontSize,
      textColor: textColor ?? this.textColor,
      bgColor: bgColor ?? this.bgColor,
      opacity: opacity ?? this.opacity,
      position: position ?? this.position,
      elements: elements ?? this.elements,
      showGrid: showGrid ?? this.showGrid,
      isHDR: isHDR ?? this.isHDR,
      multiPositions: multiPositions ?? this.multiPositions,
      watermarkOpacity: watermarkOpacity ?? this.watermarkOpacity,
      logoPath: logoPath ?? this.logoPath,
      qrCode: qrCode ?? this.qrCode,
      stickerEmoji: stickerEmoji ?? this.stickerEmoji,
      fontFamily: fontFamily ?? this.fontFamily,
      rotation: rotation ?? this.rotation,
      showLunar: showLunar ?? this.showLunar,
      showSunrise: showSunrise ?? this.showSunrise,
      showFeelsLike: showFeelsLike ?? this.showFeelsLike,
      showHumidity: showHumidity ?? this.showHumidity,
      showWindSpeed: showWindSpeed ?? this.showWindSpeed,
      showAltitude: showAltitude ?? this.showAltitude,
      showMood: showMood ?? this.showMood,
      showPeriod: showPeriod ?? this.showPeriod,
      showQuote: showQuote ?? this.showQuote,
      showCheckin: showCheckin ?? this.showCheckin,
      moodEmoji: moodEmoji ?? this.moodEmoji,
      checkinNote: checkinNote ?? this.checkinNote,
      templateStyle: templateStyle ?? this.templateStyle,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'showTimestamp': showTimestamp,
    'showGps': showGps,
    'showWeather': showWeather,
    'customLines': customLines,
    'fontSize': fontSize,
    'textColor': textColor.toARGB32(),
    'bgColor': bgColor.toARGB32(),
    'opacity': opacity,
    'position': '${position.x},${position.y}',
    'elements': elements.map((e) => e.toJson()).toList(),
    'showGrid': showGrid,
    'isHDR': isHDR,
    'multiPositions': multiPositions.map((p) => '${p.x},${p.y}').toList(),
    'watermarkOpacity': watermarkOpacity,
    'logoPath': logoPath,
    'qrCode': qrCode,
    'stickerEmoji': stickerEmoji,
    'fontFamily': fontFamily,
    'rotation': rotation,
    'showLunar': showLunar,
    'showSunrise': showSunrise,
    'showFeelsLike': showFeelsLike,
    'showHumidity': showHumidity,
    'showWindSpeed': showWindSpeed,
    'showAltitude': showAltitude,
    'showMood': showMood,
    'showPeriod': showPeriod,
    'showQuote': showQuote,
    'showCheckin': showCheckin,
    'moodEmoji': moodEmoji,
    'checkinNote': checkinNote,
    'templateStyle': templateStyle,
  };

  factory WatermarkTemplate.fromJson(Map<String, dynamic> json) {
    final posStr = json['position'] as String? ?? '0.0,0.0';
    final posParts = posStr.split(',');

    final multiPosStrs = (json['multiPositions'] as List<dynamic>?)
        ?.map((p) => p as String)
        .toList() ?? [];
    final multiPositions = multiPosStrs.map((p) {
      final parts = p.split(',');
      return Alignment(
        double.parse(parts[0]),
        double.parse(parts[1]),
      );
    }).toList();

    final customLinesRaw = json['customLines'];
    List<String> customLines = [];
    if (customLinesRaw is List) {
      customLines = customLinesRaw.map((e) => e.toString()).toList();
    } else if (customLinesRaw is String) {
      customLines = [customLinesRaw];
    }

    return WatermarkTemplate(
      id: json['id'],
      name: json['name'],
      showTimestamp: json['showTimestamp'] ?? true,
      showGps: json['showGps'] ?? true,
      showWeather: json['showWeather'] ?? false,
      customLines: customLines,
      fontSize: (json['fontSize'] ?? 16.0).toDouble(),
      textColor: Color(json['textColor'] ?? 0xFFFFFFFF),
      bgColor: Color(json['bgColor'] ?? 0x80000000),
      opacity: (json['opacity'] ?? 1.0).toDouble(),
      position: Alignment(
        double.parse(posParts[0]),
        double.parse(posParts[1]),
      ),
      elements: (json['elements'] as List<dynamic>?)
          ?.map((e) => WatermarkElement.fromJson(e))
          .toList() ?? [],
      showGrid: json['showGrid'] ?? false,
      isHDR: json['isHDR'] ?? false,
      multiPositions: multiPositions,
      watermarkOpacity: (json['watermarkOpacity'] ?? 0.8).toDouble(),
      logoPath: json['logoPath'],
      qrCode: json['qrCode'],
      stickerEmoji: json['stickerEmoji'],
      fontFamily: json['fontFamily'] ?? 'Roboto',
      rotation: (json['rotation'] ?? 0.0).toDouble(),
      showLunar: json['showLunar'] ?? false,
      showSunrise: json['showSunrise'] ?? false,
      showFeelsLike: json['showFeelsLike'] ?? false,
      showHumidity: json['showHumidity'] ?? false,
      showWindSpeed: json['showWindSpeed'] ?? false,
      showAltitude: json['showAltitude'] ?? false,
      showMood: json['showMood'] ?? false,
      showPeriod: json['showPeriod'] ?? false,
      showQuote: json['showQuote'] ?? false,
      showCheckin: json['showCheckin'] ?? false,
      moodEmoji: json['moodEmoji'],
      checkinNote: json['checkinNote'],
      templateStyle: json['templateStyle'] ?? 'simple',
    );
  }

  static WatermarkTemplate get defaultTemplate => WatermarkTemplate(
    id: 'default',
    name: '默认模板',
    showTimestamp: true,
    showGps: true,
    showWeather: false,
    customLines: [],
    fontSize: 14.0,
    position: Alignment.bottomRight,
    showGrid: false,
    isHDR: false,
    watermarkOpacity: 0.8,
    fontFamily: 'Roboto',
    rotation: 0.0,
    templateStyle: 'simple',
  );

  // 预设模板风格
  static List<WatermarkTemplate> get presetTemplates => [
    defaultTemplate,
    WatermarkTemplate(
      id: 'minimal',
      name: '简约风',
      showTimestamp: true,
      showGps: false,
      showWeather: false,
      fontSize: 12.0,
      textColor: const Color(0xFFFFFFFF),
      watermarkOpacity: 0.6,
      templateStyle: 'minimal',
    ),
    WatermarkTemplate(
      id: 'vintage',
      name: '复古风',
      showTimestamp: true,
      showGps: true,
      showWeather: true,
      showLunar: true,
      fontSize: 14.0,
      textColor: const Color(0xFFDEB887),
      bgColor: const Color(0x60000000),
      watermarkOpacity: 0.7,
      fontFamily: 'serif',
      templateStyle: 'vintage',
    ),
    WatermarkTemplate(
      id: 'cute',
      name: '可爱风',
      showTimestamp: true,
      showMood: true,
      showWeather: true,
      showQuote: true,
      fontSize: 14.0,
      textColor: const Color(0xFFFFB6C1),
      bgColor: const Color(0x40000000),
      stickerEmoji: '✨',
      watermarkOpacity: 0.8,
      templateStyle: 'cute',
    ),
    WatermarkTemplate(
      id: 'business',
      name: '商务风',
      showTimestamp: true,
      showGps: true,
      showWeather: true,
      showAltitude: true,
      showHumidity: true,
      fontSize: 12.0,
      textColor: const Color(0xFFFFFFFF),
      watermarkOpacity: 0.9,
      templateStyle: 'business',
    ),
  ];
}

class WatermarkElement {
  final WatermarkType type;
  final String? text;
  final double fontSize;
  final Color textColor;
  final Color bgColor;
  final double opacity;
  final Alignment position;

  WatermarkElement({
    required this.type,
    this.text,
    this.fontSize = 14.0,
    this.textColor = const Color(0xFFFFFFFF),
    this.bgColor = const Color(0x00000000),
    this.opacity = 1.0,
    this.position = Alignment.bottomRight,
  });

  Map<String, dynamic> toJson() => {
    'type': type.name,
    'text': text,
    'fontSize': fontSize,
    'textColor': textColor.toARGB32(),
    'bgColor': bgColor.toARGB32(),
    'opacity': opacity,
    'position': '${position.x},${position.y}',
  };

  factory WatermarkElement.fromJson(Map<String, dynamic> json) {
    final posStr = json['position'] as String? ?? '0.0,0.0';
    final posParts = posStr.split(',');
    return WatermarkElement(
      type: WatermarkType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => WatermarkType.custom,
      ),
      text: json['text'],
      fontSize: (json['fontSize'] ?? 14.0).toDouble(),
      textColor: Color(json['textColor'] ?? 0xFFFFFFFF),
      bgColor: Color(json['bgColor'] ?? 0x00000000),
      opacity: (json['opacity'] ?? 1.0).toDouble(),
      position: Alignment(
        double.parse(posParts[0]),
        double.parse(posParts[1]),
      ),
    );
  }
}

class GpsData {
  final double latitude;
  final double longitude;
  final String? address;
  final String? district;
  final double? altitude;         // 海拔

  GpsData({
    required this.latitude,
    required this.longitude,
    this.address,
    this.district,
    this.altitude,
  });

  String get formattedCoords => '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';

  String get shortAddress => district ?? address ?? formattedCoords;

  String get altitudeStr => altitude != null ? '${altitude!.toStringAsFixed(0)}m' : '';
}

class WeatherData {
  final String condition;
  final String temperature;
  final String? icon;
  final String? humidity;
  final String? windSpeed;
  final double? feelsLike;        // 体感温度
  final String? sunrise;          // 日出
  final String? sunset;           // 日落
  final String? lunarDate;        // 农历

  WeatherData({
    required this.condition,
    required this.temperature,
    this.icon,
    this.humidity,
    this.windSpeed,
    this.feelsLike,
    this.sunrise,
    this.sunset,
    this.lunarDate,
  });

  String get displayText => '$condition $temperature';

  String get feelsLikeStr => feelsLike != null ? '${feelsLike!.toStringAsFixed(0)}°C' : '';

  String get humidityStr => humidity ?? '';

  String get windSpeedStr => windSpeed ?? '';
}

class Album {
  final String id;
  final String name;
  final String coverPath;
  final List<String> photoPaths;
  final DateTime createdAt;

  Album({
    required this.id,
    required this.name,
    this.coverPath = '',
    this.photoPaths = const [],
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'coverPath': coverPath,
    'photoPaths': photoPaths,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      id: json['id'],
      name: json['name'],
      coverPath: json['coverPath'] ?? '',
      photoPaths: (json['photoPaths'] as List<dynamic>?)
          ?.map((e) => e.toString())
          .toList() ?? [],
      createdAt: DateTime.tryParse(json['createdAt'] ?? '') ?? DateTime.now(),
    );
  }
}
