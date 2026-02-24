import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../models/route_model.dart';
import '../models/stop_model.dart';
import '../core/services/firebase_service.dart';

class RouteProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  List<RouteModel> _routes = [];
  bool _isLoading = false;
  String? _error;

  // Detay sayfası için seçili rota ve durakları
  RouteModel? _selectedRoute;
  List<StopModel> _selectedRouteStops = [];

  List<RouteModel> get routes => _routes;
  bool get isLoading => _isLoading;
  String? get error => _error;

  RouteModel? get selectedRoute => _selectedRoute;
  List<StopModel> get selectedRouteStops => _selectedRouteStops;

  RouteModel? get defaultRoute {
    try {
      return _routes.firstWhere((r) => r.isDefault);
    } catch (e) {
      return _routes.isNotEmpty ? _routes.first : null;
    }
  }

  void listenToRoutes(String userId) {
    _isLoading = true;
    notifyListeners();

    _firebaseService
        .getUserRoutes(userId)
        .listen(
          (routes) {
            _routes = routes;
            _isLoading = false;
            notifyListeners();
          },
          onError: (e) {
            _error = e.toString();
            _isLoading = false;
            notifyListeners();
          },
        );
  }

  Future<void> loadRouteDetails(RouteModel route) async {
    _selectedRoute = route;
    _isLoading = true;
    notifyListeners();

    try {
      _selectedRouteStops = await _firebaseService.getRouteStops(route.id);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSelection() {
    _selectedRoute = null;
    _selectedRouteStops = [];
    notifyListeners();
  }

  Future<void> saveRouteWithStops(
    RouteModel route,
    List<StopModel> stops,
  ) async {
    try {
      _isLoading = true;
      notifyListeners();

      final routeId = await _firebaseService.saveRoute(route);

      // Stop modellerine routeId ekle
      final stopsWithRouteId = stops
          .map((s) => s.copyWith(routeId: routeId))
          .toList();

      await _firebaseService.saveRouteStops(routeId, stopsWithRouteId);
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
