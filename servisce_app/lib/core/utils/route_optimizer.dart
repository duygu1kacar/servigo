import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/maps_service.dart';
import '../../models/stop_model.dart';

class OptimizedRoute {
  final List<StopModel> stops;
  final List<LatLng> polylinePoints;
  final double totalDistance; // km
  final int estimatedDuration; // dakika

  OptimizedRoute({
    required this.stops,
    required this.polylinePoints,
    required this.totalDistance,
    required this.estimatedDuration,
  });
}

class RouteOptimizer {
  final MapsService _mapsService;

  RouteOptimizer(this._mapsService);

  // Güzergahı optimize et
  Future<OptimizedRoute> optimizeRoute({
    required LatLng start,
    required LatLng end,
    required List<StopModel> stops,
    List<String>? skipStopIds, // Geçici atlanacak duraklar
  }) async {
    // Atlanacak durakları filtrele
    final activeStops = stops
        .where((stop) => !(skipStopIds?.contains(stop.id) ?? false))
        .toList();

    if (activeStops.isEmpty) {
      // Eğer hiç durak yoksa sadece başlangıç ve bitiş
      final result = await _mapsService.calculateOptimalRoute(
        origin: start,
        destination: end,
        waypoints: [],
      );

      return OptimizedRoute(
        stops: [],
        polylinePoints: result.polylinePoints,
        totalDistance: result.totalDistanceKm,
        estimatedDuration: result.totalDurationMinutes,
      );
    }

    // Waypoint'leri oluştur
    final waypoints = activeStops
        .map((stop) => LatLng(stop.location.latitude, stop.location.longitude))
        .toList();

    // Google Directions API'den rota al
    final result = await _mapsService.calculateOptimalRoute(
      origin: start,
      destination: end,
      waypoints: waypoints,
    );

    // Durakları optimize edilmiş sıraya göre yeniden sırala
    // result.optimizedWaypointOrder bize waypoint indexlerini verir (0..N-1)
    final optimizedStops = result.optimizedWaypointOrder
        .map((index) => activeStops[index])
        .toList();

    // Sıra numaralarını güncelle
    for (int i = 0; i < optimizedStops.length; i++) {
      optimizedStops[i] = optimizedStops[i].copyWith(order: i + 1);
    }

    return OptimizedRoute(
      stops: optimizedStops,
      polylinePoints: result.polylinePoints,
      totalDistance: result.totalDistanceKm,
      estimatedDuration: result.totalDurationMinutes,
    );
  }
}
