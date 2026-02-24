import 'dart:convert';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:flutter_polyline_points/flutter_polyline_points.dart';
import 'package:http/http.dart' as http;
import 'package:geocoding/geocoding.dart';
import 'package:flutter/foundation.dart';

class RouteResult {
  final List<LatLng> polylinePoints;
  final List<int> optimizedWaypointOrder;
  final int totalDistanceMeters;
  final int totalDurationSeconds;

  RouteResult({
    required this.polylinePoints,
    required this.optimizedWaypointOrder,
    required this.totalDistanceMeters,
    required this.totalDurationSeconds,
  });

  double get totalDistanceKm => totalDistanceMeters / 1000;
  int get totalDurationMinutes => (totalDurationSeconds / 60).round();
}

class MapsService {
  // TODO: Replace with your actual API Key or retrieve from secure storage/environment
  final String _apiKey = 'YOUR_GOOGLE_MAPS_API_KEY';

  // Rota hesaplama (Google Directions API)
  Future<RouteResult> calculateOptimalRoute({
    required LatLng origin,
    required LatLng destination,
    required List<LatLng> waypoints,
  }) async {
    if (_apiKey == 'YOUR_GOOGLE_MAPS_API_KEY') {
      // Dummy response for development if no key is present
      // In production, this should throw or handle gracefully
      debugPrint('Warning: API Key not set. Returning dummy route.');
      return RouteResult(
        polylinePoints: [origin, destination],
        optimizedWaypointOrder: List.generate(
          waypoints.length,
          (index) => index,
        ),
        totalDistanceMeters: 1000,
        totalDurationSeconds: 600,
      );
    }

    final waypointsStr = waypoints
        .map((w) => '${w.latitude},${w.longitude}')
        .join('|');

    final url =
        'https://maps.googleapis.com/maps/api/directions/json'
        '?origin=${origin.latitude},${origin.longitude}'
        '&destination=${destination.latitude},${destination.longitude}'
        '&waypoints=optimize:true|$waypointsStr'
        '&key=$_apiKey';

    final response = await http.get(Uri.parse(url));
    final data = json.decode(response.body);

    if (data['status'] != 'OK') {
      throw Exception('Rota hesaplanamadı: ${data['status']}');
    }

    final route = data['routes'][0];
    final waypointOrder = route['waypoint_order'] as List<dynamic>;

    // Polyline decode
    final polylinePoints = PolylinePoints();
    final points = polylinePoints.decodePolyline(
      route['overview_polyline']['points'],
    );

    // Toplam mesafe ve süre
    int totalDistance = 0;
    int totalDuration = 0;
    for (var leg in route['legs']) {
      totalDistance += leg['distance']['value'] as int;
      totalDuration += leg['duration']['value'] as int;
    }

    return RouteResult(
      polylinePoints: points
          .map((p) => LatLng(p.latitude, p.longitude))
          .toList(),
      optimizedWaypointOrder: waypointOrder.cast<int>(),
      totalDistanceMeters: totalDistance,
      totalDurationSeconds: totalDuration,
    );
  }

  // Adres -> Koordinat (Geocoding)
  Future<LatLng> getCoordinatesFromAddress(String address) async {
    try {
      final locations = await locationFromAddress(address);
      if (locations.isEmpty) throw Exception('Adres bulunamadı');

      return LatLng(locations[0].latitude, locations[0].longitude);
    } catch (e) {
      throw Exception('Adres bulunamadı: $e');
    }
  }

  // Koordinat -> Adres (Reverse Geocoding)
  Future<String> getAddressFromCoordinates(double lat, double lng) async {
    try {
      final placemarks = await placemarkFromCoordinates(lat, lng);
      if (placemarks.isEmpty) return 'Bilinmeyen Konum';

      final place = placemarks[0];
      return '${place.street}, ${place.subLocality}, ${place.locality}';
    } catch (e) {
      return 'Bilinmeyen Konum';
    }
  }
}
