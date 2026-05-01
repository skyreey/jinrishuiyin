import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../models/watermark_template.dart';
import '../../utils/config.dart';

class WeatherService {
  static Future<WeatherData?> getWeather(double lat, double lon) async {
    try {
      final url = '${AppConfig.weatherBaseUrl}/weather?lat=$lat&lon=$lon&appid=${AppConfig.apiKey}&units=metric&lang=zh_cn';
      final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return WeatherData(
          condition: _getWeatherIcon(data['weather'][0]['main']),
          temperature: '${data['main']['temp'].toStringAsFixed(0)}°C',
          humidity: '${data['main']['humidity']}%',
          windSpeed: '${data['wind']['speed']}m/s',
          feelsLike: (data['main']['feels_like'] as num?)?.toDouble(),
        );
      }
    } catch (_) {}
    return null;
  }

  static String _getWeatherIcon(String main) {
    switch (main.toLowerCase()) {
      case 'clear':
        return '☀️';
      case 'clouds':
        return '☁️';
      case 'rain':
        return '🌧️';
      case 'drizzle':
        return '🌦️';
      case 'thunderstorm':
        return '⛈️';
      case 'snow':
        return '❄️';
      case 'mist':
      case 'fog':
        return '🌫️';
      default:
        return '🌡️';
    }
  }

  static WeatherData getMockWeather() {
    return WeatherData(
      condition: '☀️',
      temperature: '25°C',
      humidity: '60%',
      windSpeed: '2m/s',
    );
  }
}
