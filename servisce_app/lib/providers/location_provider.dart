import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import '../core/services/location_service.dart';
import '../core/services/firebase_service.dart';

class LocationProvider extends ChangeNotifier {
  final LocationService _locationService = LocationService();
  final FirebaseService _firebaseService = FirebaseService();

  StreamSubscription<Position>? _positionStream;
  Position? _currentPosition;
  String? _currentSessionId;
  DateTime? _lastUpdate;

  Position? get currentPosition => _currentPosition;
  bool get isTracking => _positionStream != null;

  void startTracking({String? sessionId}) async {
    _currentSessionId = sessionId;

    // Önce izin kontrolü
    if (!await _locationService.checkPermission()) {
      debugPrint('Locaiton permission denied');
      return;
    }

    // Mevcut konumu hemen al
    _currentPosition = await _locationService.getCurrentLocation();
    notifyListeners();

    // Stream başlat
    _positionStream = _locationService.getLocationStream().listen((
      Position position,
    ) {
      _currentPosition = position;
      notifyListeners();

      // Eğer aktif bir session varsa Firestore'a kaydet (her 30 saniyede)
      if (_currentSessionId != null) {
        _updateLocationInFirestore(position);
      }
    });
  }

  void _updateLocationInFirestore(Position position) async {
    final now = DateTime.now();
    if (_lastUpdate == null ||
        now.difference(_lastUpdate!) > const Duration(seconds: 30)) {
      await _firebaseService.updateSessionLocation(
        _currentSessionId!,
        position.latitude,
        position.longitude,
      );

      _lastUpdate = now;
    }
  }

  void stopTracking() {
    _positionStream?.cancel();
    _positionStream = null;
    _currentSessionId = null;
    _lastUpdate = null;
    notifyListeners();
  }

  @override
  void dispose() {
    stopTracking();
    super.dispose();
  }
}
