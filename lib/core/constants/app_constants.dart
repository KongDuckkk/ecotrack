class AppConstants {
  /// Lay tai: https://aistudio.google.com/apikey
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY';

  /// Lay tai: https://console.cloud.google.com (bat Distance Matrix API)
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  /// Lay tai: https://openweathermap.org/api
  static const String openWeatherApiKey = 'YOUR_OPENWEATHER_API_KEY';

  static const String openWeatherBaseUrl = 'https://api.openweathermap.org/data/2.5';
  static const String geminiBaseUrl = 'https://generativelanguage.googleapis.com/v1beta';
  static const String geminiModel = 'gemini-1.5-flash';

  static const Map<String, double> emissionFactors = {
    'motorcycle': 0.103,
    'car_gasoline': 0.192,
    'car_electric': 0.053,
    'bus': 0.089,
    'bicycle': 0.0,
    'walking': 0.0,
    'airplane': 0.255,
    'beef_meal': 6.61,
    'pork_meal': 1.72,
    'chicken_meal': 0.97,
    'vegetarian_meal': 0.39,
    'vegan_meal': 0.17,
    'seafood_meal': 1.34,
    'electricity': 0.4936,
    'water': 0.344,
    'waste_landfill': 0.5,
    'waste_recycled': 0.021,
  };

  static const double averageDailyCarbon = 16.7;
  static const String usersCollection = 'users';
  static const String activitiesCollection = 'activities';

  static bool get hasGeminiKey =>
      geminiApiKey != 'YOUR_GEMINI_API_KEY' && geminiApiKey.isNotEmpty;
  static bool get hasGoogleMapsKey =>
      googleMapsApiKey != 'YOUR_GOOGLE_MAPS_API_KEY' && googleMapsApiKey.isNotEmpty;
  static bool get hasOpenWeatherKey =>
      openWeatherApiKey != 'YOUR_OPENWEATHER_API_KEY' && openWeatherApiKey.isNotEmpty;
}
