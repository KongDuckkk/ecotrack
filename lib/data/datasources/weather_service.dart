import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/app_constants.dart';

class WeatherData {
  final String city;
  final double temperature;
  final String description;
  final String icon;
  final double carbonImpact; // extra kg CO2 due to weather

  const WeatherData({
    required this.city,
    required this.temperature,
    required this.description,
    required this.icon,
    required this.carbonImpact,
  });

  String get carbonImpactText {
    if (carbonImpact > 0) {
      return 'Thời tiết nóng → tiêu thụ điều hòa nhiều hơn +${carbonImpact.toStringAsFixed(1)}kg CO2';
    } else if (carbonImpact < 0) {
      return 'Thời tiết dễ chịu → ít dùng điều hòa, tiết kiệm ${carbonImpact.abs().toStringAsFixed(1)}kg CO2';
    }
    return 'Thời tiết bình thường, không ảnh hưởng đặc biệt';
  }
}

class WeatherService {
  static Future<WeatherData> getWeather({
    double lat = 10.8231,
    double lon = 106.6297,
  }) async {
    if (AppConstants.openWeatherApiKey == 'YOUR_OPENWEATHER_API_KEY') {
      return _getMockWeather();
    }

    try {
      final response = await http.get(Uri.parse(
          '${AppConstants.openWeatherBaseUrl}/weather?lat=$lat&lon=$lon&appid=${AppConstants.openWeatherApiKey}&units=metric&lang=vi'));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final temp = data['main']['temp'].toDouble();
        final description = data['weather'][0]['description'];
        final icon = data['weather'][0]['icon'];

        // Calculate carbon impact based on temperature
        double carbonImpact = 0;
        if (temp > 33) carbonImpact = 1.5; // Very hot -> more AC
        else if (temp > 30) carbonImpact = 0.8;
        else if (temp < 20) carbonImpact = -0.3; // Cool -> less AC
        else carbonImpact = -0.5;

        return WeatherData(
          city: data['name'],
          temperature: temp,
          description: description,
          icon: icon,
          carbonImpact: carbonImpact,
        );
      }
    } catch (e) {
      // ignore
    }

    return _getMockWeather();
  }

  static WeatherData _getMockWeather() {
    return const WeatherData(
      city: 'Hồ Chí Minh',
      temperature: 34.0,
      description: 'nắng nóng',
      icon: '01d',
      carbonImpact: 1.2,
    );
  }
}
