import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:ecotrack/core/constants/app_constants.dart';

class LocationService {
  static Future<Position?> getCurrentPosition() async {
    try {
      LocationPermission perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
        if (perm == LocationPermission.denied) return null;
      }
      if (perm == LocationPermission.deniedForever) return null;
      return await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
    } catch (_) {
      return null;
    }
  }

  static double calculateDistance({required double lat1, required double lon1, required double lat2, required double lon2}) {
    const r = 6371.0;
    final dLat = _rad(lat2 - lat1);
    final dLon = _rad(lon2 - lon1);
    final a = sin(dLat / 2) * sin(dLat / 2) + cos(_rad(lat1)) * cos(_rad(lat2)) * sin(dLon / 2) * sin(dLon / 2);
    return r * 2 * atan2(sqrt(a), sqrt(1 - a));
  }

  static double _rad(double deg) => deg * pi / 180;

  static Future<double?> getDistanceFromGoogle({required String origin, required String destination}) async {
    if (!AppConstants.hasGoogleMapsKey) {
      await Future.delayed(const Duration(milliseconds: 800));
      return 5.0 + (origin.length % 15).toDouble();
    }
    try {
      final url = Uri.parse(
          'https://maps.googleapis.com/maps/api/distancematrix/json?origins=${Uri.encodeComponent(origin)}&destinations=${Uri.encodeComponent(destination)}&units=metric&key=${AppConstants.googleMapsApiKey}');
      final res = await http.get(url);
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final status = data['rows']?[0]?['elements']?[0]?['status'];
        if (status == 'OK') {
          final meters = data['rows'][0]['elements'][0]['distance']['value'];
          return meters / 1000.0;
        }
      }
    } catch (_) {}
    return null;
  }
}
