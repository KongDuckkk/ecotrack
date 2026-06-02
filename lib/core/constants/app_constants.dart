class AppConstants {
  // API Keys - Replace with your actual keys
  static const String googleMapsApiKey = 'YOUR_GOOGLE_MAPS_API_KEY';
  static const String openWeatherApiKey = 'YOUR_OPENWEATHER_API_KEY';
  static const String carbonInterfaceApiKey = 'YOUR_CARBON_INTERFACE_API_KEY';
  static const String geminiApiKey = 'YOUR_GEMINI_API_KEY';

  // API Base URLs
  static const String openWeatherBaseUrl =
      'https://api.openweathermap.org/data/2.5';
  static const String carbonInterfaceBaseUrl =
      'https://www.carboninterface.com/api/v1';
  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta';

  // Carbon Emission Factors (kg CO2 per unit)
  static const Map<String, double> emissionFactors = {
    // Transportation (kg CO2 per km)
    'motorcycle': 0.103,
    'car_gasoline': 0.192,
    'car_electric': 0.053,
    'bus': 0.089,
    'bicycle': 0.0,
    'walking': 0.0,
    'airplane': 0.255,

    // Food (kg CO2 per meal)
    'beef_meal': 6.61,
    'pork_meal': 1.72,
    'chicken_meal': 0.97,
    'vegetarian_meal': 0.39,
    'vegan_meal': 0.17,
    'seafood_meal': 1.34,

    // Energy (kg CO2 per kWh)
    'electricity': 0.4936, // Vietnam grid factor

    // Water (kg CO2 per m3)
    'water': 0.344,

    // Waste (kg CO2 per kg)
    'waste_landfill': 0.5,
    'waste_recycled': 0.021,
  };

  // Average Vietnamese daily carbon footprint (kg)
  static const double averageDailyCarbon = 16.7;

  // Firestore collections
  static const String usersCollection = 'users';
  static const String activitiesCollection = 'activities';
  static const String leaderboardCollection = 'leaderboard';
}
