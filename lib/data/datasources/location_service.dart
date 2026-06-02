import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import '../../core/constants/app_constants.dart';

class LocationService {
  /// Get current position with permission handling
  static Future<Position?> getCurrentPosition() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }
      if (permission == LocationPermission.deniedForever) return null;

      return await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );
    } catch (e) {
      return null;
    }
  }

  /// Calculate distance between two lat/lng points (Haversine formula)
  static double calculateDistance({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    const R = 6371.0; // Earth radius in km
    final dLat = _toRad(lat2 - lat1);
    final dLon = _toRad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) +
        cos(_toRad(lat1)) *
            cos(_toRad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    final c = 2 * atan2(sqrt(a), sqrt(1 - a));
    return R * c;
  }

  static double _toRad(double deg) => deg * pi / 180;

  /// Get distance using Google Maps Distance Matrix API
  static Future<double?> getDistanceFromGoogle({
    required String origin,
    required String destination,
  }) async {
    if (AppConstants.googleMapsApiKey == 'YOUR_GOOGLE_MAPS_API_KEY') {
      // Return mock distance for demo
      return _mockDistance(origin, destination);
    }

    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/distancematrix/json'
        '?origins=${Uri.encodeComponent(origin)}'
        '&destinations=${Uri.encodeComponent(destination)}'
        '&units=metric'
        '&key=${AppConstants.googleMapsApiKey}',
      );

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final distanceMeters = data['rows'][0]['elements'][0]['distance']['value'];
        return distanceMeters / 1000.0; // Convert to km
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  /// Geocode an address to coordinates
  static Future<Map<String, double>?> geocodeAddress(String address) async {
    if (AppConstants.googleMapsApiKey == 'YOUR_GOOGLE_MAPS_API_KEY') {
      // Return mock coordinates (Ho Chi Minh City)
      return {'lat': 10.8231, 'lng': 106.6297};
    }

    try {
      final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/geocode/json'
        '?address=${Uri.encodeComponent(address)}'
        '&key=${AppConstants.googleMapsApiKey}',
      );

      final response = await http.get(url);
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        if (data['results'].isNotEmpty) {
          final location = data['results'][0]['geometry']['location'];
          return {
            'lat': location['lat'].toDouble(),
            'lng': location['lng'].toDouble(),
          };
        }
      }
    } catch (e) {
      // ignore
    }
    return null;
  }

  static double _mockDistance(String origin, String destination) {
    // Realistic mock distances for common HCM City routes
    final routes = {
      'quan 1-quan 3': 2.5,
      'quan 1-quan 7': 8.0,
      'quan 1-binh thanh': 5.0,
      'quan 1-thu duc': 15.0,
      'nha-cong ty': 10.0,
    };
    // Return random realistic distance if route not found
    return routes.values.elementAt(
      (origin.length + destination.length) % routes.length,
    );
  }
}
