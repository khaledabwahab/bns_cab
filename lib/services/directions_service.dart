import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/constants.dart';

class DirectionsRoute {
  final List<List<double>> polylinePoints;
  final double distanceMeters;
  final int durationSeconds;

  const DirectionsRoute({
    required this.polylinePoints,
    required this.distanceMeters,
    required this.durationSeconds,
  });
}

class DirectionsService {
  Future<DirectionsRoute?> getRoute({
    required double originLat,
    required double originLng,
    required double destLat,
    required double destLng,
  }) async {
    final apiKey = AppConstants.googleApiKey;
    if (apiKey.isEmpty) return null;
    final url = Uri.parse(
        'https://maps.googleapis.com/maps/api/directions/json?origin=$originLat,$originLng&destination=$destLat,$destLng&key=$apiKey');
    final resp = await http.get(url);
    if (resp.statusCode != 200) return null;
    final data = json.decode(resp.body) as Map<String, dynamic>;
    final routes = data['routes'] as List<dynamic>;
    if (routes.isEmpty) return null;
    final route = routes.first as Map<String, dynamic>;
    final leg = (route['legs'] as List).first as Map<String, dynamic>;
    final distanceMeters = (leg['distance']['value'] as num).toDouble();
    final durationSeconds = (leg['duration']['value'] as num).toInt();
    final encoded = (route['overview_polyline']
        as Map<String, dynamic>)['points'] as String;
    final decoded = _decodePolyline(encoded);
    return DirectionsRoute(
      polylinePoints: decoded,
      distanceMeters: distanceMeters,
      durationSeconds: durationSeconds,
    );
  }

  List<List<double>> _decodePolyline(String polyline) {
    int index = 0, len = polyline.length;
    int lat = 0, lng = 0;
    final coords = <List<double>>[];

    while (index < len) {
      int b, shift = 0, result = 0;
      do {
        b = polyline.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dlat;

      shift = 0;
      result = 0;
      do {
        b = polyline.codeUnitAt(index++) - 63;
        result |= (b & 0x1f) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dlng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dlng;

      coords.add([lat / 1E5, lng / 1E5]);
    }
    return coords;
  }
}
