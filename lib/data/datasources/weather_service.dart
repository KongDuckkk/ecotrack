import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:ecotrack/core/constants/app_constants.dart';

class WeatherData {
  final String city;
  final double temperature;
  final String description;
  final double carbonImpact;

  const WeatherData({
    required this.city,
    required this.temperature,
    required this.description,
    required this.carbonImpact,
  });

  String get carbonImpactText {
    if (carbonImpact > 0) {
      return 'Thoi tiet nong -> dieu hoa nhieu hon +${carbonImpact.toStringAsFixed(1)}kg CO2';
    } else if (carbonImpact < 0) {
      return 'Thoi tiet de chiu -> it dung dieu hoa, tiet kiem ${carbonImpact.abs().toStringAsFixed(1)}kg CO2';
    }
    return 'Thoi tiet binh thuong';
  }
}

class WeatherService {
  static Future<WeatherData> getWeather({double lat = 10.8231, double lon = 106.6297}) async {
    if (!AppConstants.hasOpenWeatherKey) {
      return const WeatherData(city: 'Ho Chi Minh', temperature: 34.0, description: 'nang nong (mock)', carbonImpact: 1.2);
    }
    try {
      final res = await http.get(Uri.parse(
          '${AppConstants.openWeatherBaseUrl}/weather?lat=$lat&lon=$lon&appid=${AppConstants.openWeatherApiKey}&units=metric&lang=vi'));
      if (res.statusCode == 200) {
        final d = jsonDecode(res.body);
        final temp = (d['main']['temp'] as num).toDouble();
        double impact;
        if (temp > 33) {
          impact = 1.5;
        } else if (temp > 30) {
          impact = 0.8;
        } else if (temp < 20) {
          impact = -0.5;
        } else {
          impact = -0.3;
        }
        return WeatherData(city: d['name'] ?? 'Viet Nam', temperature: temp, description: d['weather'][0]['description'] ?? '', carbonImpact: impact);
      }
    } catch (_) {}
    return const WeatherData(city: 'Ho Chi Minh', temperature: 34.0, description: 'nang nong (fallback)', carbonImpact: 1.2);
  }
}
