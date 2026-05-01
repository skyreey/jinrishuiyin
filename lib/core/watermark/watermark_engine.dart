import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:qr_flutter/qr_flutter.dart';
import '../../models/watermark_template.dart';
import '../../core/date/lunar_service.dart';
import '../../core/weather/sunrise_service.dart';
import '../../services/quote_service.dart';

class WatermarkEngine {
  static Future<Uint8List> addWatermark({
    required Uint8List imageBytes,
    required WatermarkTemplate template,
    GpsData? gpsData,
    WeatherData? weatherData,
  }) async {
    var image = img.decodeImage(imageBytes);
    if (image == null) throw Exception('Failed to decode image');

    // Apply rotation if set
    if (template.rotation != 0) {
      image = img.copyRotate(image, angle: template.rotation);
    }

    // Build and draw watermark elements
    final elements = _buildElements(template, gpsData, weatherData, image.width, image.height);

    for (final elem in elements) {
      _drawWatermarkElement(image, elem);
    }

    // Draw logo if set
    if (template.logoPath != null && template.logoPath!.isNotEmpty) {
      await _drawLogo(image, template.logoPath!, template.multiPositions.isNotEmpty
          ? template.multiPositions.first
          : template.position);
    }

    // Draw QR code if set
    if (template.qrCode != null && template.qrCode!.isNotEmpty) {
      await _drawQRCode(image, template.qrCode!, template.multiPositions.isNotEmpty
          ? template.multiPositions.last
          : template.position);
    }

    // Draw sticker emoji if set
    if (template.stickerEmoji != null && template.stickerEmoji!.isNotEmpty) {
      _drawSticker(image, template.stickerEmoji!, template.multiPositions.isNotEmpty
          ? template.multiPositions.first
          : template.position);
    }

    return Uint8List.fromList(img.encodeJpg(image, quality: 95));
  }

  static List<_DrawElement> _buildElements(
    WatermarkTemplate template,
    GpsData? gpsData,
    WeatherData? weatherData,
    int imageWidth,
    int imageHeight,
  ) {
    final elements = <_DrawElement>[];
    final now = DateTime.now();

    // Get positions to draw
    final positions = template.multiPositions.isNotEmpty
        ? template.multiPositions
        : [template.position];

    for (final pos in positions) {
      int yOffset = 0;

      if (template.showTimestamp) {
        elements.add(_DrawElement(
          text: _formatTimestamp(now),
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // 农历日期
      if (template.showLunar) {
        final lunar = LunarService.getLunarDate(now);
        elements.add(_DrawElement(
          text: lunar.toString(),
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // 日出日落
      if (template.showSunrise && gpsData != null) {
        final sunTimes = SunriseService.getSunriseSunset(
          gpsData.latitude,
          gpsData.longitude,
          now,
        );
        elements.add(_DrawElement(
          text: '日出 ${sunTimes.sunriseStr} 日落 ${sunTimes.sunsetStr}',
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      if (template.showGps && gpsData != null) {
        elements.add(_DrawElement(
          text: gpsData.shortAddress,
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // 海拔高度
      if (template.showAltitude && gpsData != null && gpsData.altitude != null) {
        elements.add(_DrawElement(
          text: '海拔 ${gpsData.altitudeStr}',
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      if (template.showWeather && weatherData != null) {
        elements.add(_DrawElement(
          text: weatherData.displayText,
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // 体感温度
      if (template.showFeelsLike && weatherData != null && weatherData.feelsLike != null) {
        elements.add(_DrawElement(
          text: '体感 ${weatherData.feelsLikeStr}',
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // 湿度
      if (template.showHumidity && weatherData != null && weatherData.humidity != null) {
        elements.add(_DrawElement(
          text: '湿度 ${weatherData.humidityStr}',
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // 风速
      if (template.showWindSpeed && weatherData != null && weatherData.windSpeed != null) {
        elements.add(_DrawElement(
          text: '风速 ${weatherData.windSpeedStr}',
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // 心情
      if (template.showMood && template.moodEmoji != null) {
        elements.add(_DrawElement(
          text: template.moodEmoji!,
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // 经期
      if (template.showPeriod) {
        elements.add(_DrawElement(
          text: '经期记录',
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // 每日一言
      if (template.showQuote) {
        final quote = QuoteService.getDailyQuote();
        elements.add(_DrawElement(
          text: quote.length > 30 ? '${quote.substring(0, 30)}...' : quote,
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // 打卡
      if (template.showCheckin) {
        final checkinText = template.checkinNote ?? '已打卡';
        elements.add(_DrawElement(
          text: checkinText,
          position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
          fontSize: template.fontSize,
          textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
          bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
          fontFamily: template.fontFamily,
        ));
        yOffset += 20;
      }

      // Draw custom lines
      if (template.customLines.isNotEmpty) {
        for (final line in template.customLines) {
          if (line.isNotEmpty) {
            elements.add(_DrawElement(
              text: line,
              position: _alignmentToOffset(pos, imageWidth, imageHeight, yOffset),
              fontSize: template.fontSize,
              textColor: template.textColor.withValues(alpha: template.watermarkOpacity),
              bgColor: template.bgColor.withValues(alpha: template.watermarkOpacity),
              fontFamily: template.fontFamily,
            ));
            yOffset += 20;
          }
        }
      }
    }

    return elements;
  }

  static String _formatTimestamp(DateTime dt) {
    return '${dt.year}-${_pad(dt.month)}-${_pad(dt.day)} '
        '${_pad(dt.hour)}:${_pad(dt.minute)}:${_pad(dt.second)}';
  }

  static String _pad(int n) => n.toString().padLeft(2, '0');

  static Offset _alignmentToOffset(Alignment alignment, int imageWidth, int imageHeight, int yOffset) {
    const padding = 20.0;
    const watermarkWidth = 150.0;
    const watermarkHeight = 30.0;

    // 根据对齐方式计算x坐标
    double x;
    if (alignment.x < -0.5) {
      x = padding;
    } else if (alignment.x > 0.5) {
      x = imageWidth - padding - watermarkWidth;
    } else {
      x = (imageWidth - watermarkWidth) / 2;
    }

    // 根据对齐方式计算y坐标
    double y;
    if (alignment.y < -0.5) {
      // top
      y = padding + yOffset;
    } else if (alignment.y > 0.5) {
      // bottom
      y = imageHeight - padding - watermarkHeight - yOffset;
    } else {
      // center
      y = (imageHeight - watermarkHeight) / 2 + yOffset;
    }

    return Offset(x, y);
  }

  static void _drawWatermarkElement(img.Image image, _DrawElement elem) {
    final font = img.arial24;

    // 计算背景宽度：中文按24像素，英文按12像素
    double bgWidth = 0;
    for (int i = 0; i < elem.text.length; i++) {
      final char = elem.text[i];
      if (char.codeUnitAt(0) > 127) {
        // 中文字符
        bgWidth += 24;
      } else {
        bgWidth += 12;
      }
    }
    bgWidth += 20; // padding

    const bgHeight = 30;

    img.fillRect(
      image,
      x1: elem.position.dx.toInt(),
      y1: elem.position.dy.toInt(),
      x2: (elem.position.dx + bgWidth).toInt(),
      y2: (elem.position.dy + bgHeight).toInt(),
      color: img.ColorRgba8(
        (elem.bgColor.r * 255).round().clamp(0, 255),
        (elem.bgColor.g * 255).round().clamp(0, 255),
        (elem.bgColor.b * 255).round().clamp(0, 255),
        (elem.bgColor.a * 255).round().clamp(0, 255),
      ),
    );

    img.drawString(
      image,
      elem.text,
      font: font,
      x: elem.position.dx.toInt() + 10,
      y: elem.position.dy.toInt() + 5,
      color: img.ColorRgba8(
        (elem.textColor.r * 255).round().clamp(0, 255),
        (elem.textColor.g * 255).round().clamp(0, 255),
        (elem.textColor.b * 255).round().clamp(0, 255),
        (elem.textColor.a * 255).round().clamp(0, 255),
      ),
    );
  }

  static Future<void> _drawLogo(img.Image image, String logoPath, Alignment position) async {
    final offset = _alignmentToOffset(position, image.width, image.height, 0);
    img.drawRect(
      image,
      x1: offset.dx.toInt(),
      y1: offset.dy.toInt(),
      x2: (offset.dx + 60).toInt(),
      y2: (offset.dy + 30).toInt(),
      color: img.ColorRgba8(255, 255, 255, 200),
    );
  }

  static Future<void> _drawQRCode(img.Image image, String data, Alignment position) async {
    try {
      final qrData = await QrPainter(
        data: data,
        version: QrVersions.auto,
        color: Colors.black,
        emptyColor: Colors.white,
      ).toImageData(100);

      if (qrData != null) {
        final offset = _alignmentToOffset(position, image.width, image.height, 0);
        img.drawRect(
          image,
          x1: offset.dx.toInt(),
          y1: offset.dy.toInt(),
          x2: (offset.dx + 60).toInt(),
          y2: (offset.dy + 60).toInt(),
          color: img.ColorRgba8(0, 0, 0, 255),
        );
      }
    } catch (e) {
      // QR drawing failed, skip
    }
  }

  static void _drawSticker(img.Image image, String emoji, Alignment position) {
    final offset = _alignmentToOffset(position, image.width, image.height, 0);
    img.drawString(
      image,
      emoji,
      font: img.arial24,
      x: offset.dx.toInt(),
      y: offset.dy.toInt(),
      color: img.ColorRgba8(255, 255, 255, 255),
    );
  }

  static Future<Uint8List> applyBeautyFilter(
    Uint8List imageBytes, {
    double level = 0.5,
    double brightness = 0.0,
    double saturation = 1.0,
  }) async {
    var image = img.decodeImage(imageBytes);
    if (image == null) return imageBytes;

    // Apply beauty filter: slight blur for smoothing + brightness
    if (level > 0) {
      image = img.gaussianBlur(image, radius: (level * 3).toInt());
    }

    // Apply brightness adjustment
    if (brightness != 0) {
      image = img.adjustColor(image, brightness: brightness);
    }

    // Apply saturation adjustment
    if (saturation != 1.0) {
      image = img.adjustColor(image, saturation: saturation);
    }

    return Uint8List.fromList(img.encodeJpg(image, quality: 95));
  }
}

class _DrawElement {
  final String text;
  final Offset position;
  final double fontSize;
  final Color textColor;
  final Color bgColor;
  final String fontFamily;

  _DrawElement({
    required this.text,
    required this.position,
    required this.fontSize,
    required this.textColor,
    required this.bgColor,
    this.fontFamily = 'Roboto',
  });
}
