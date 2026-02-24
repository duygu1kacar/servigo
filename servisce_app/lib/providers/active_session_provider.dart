import 'package:flutter/material.dart';
import '../models/active_session_model.dart';
import '../models/stop_model.dart';
import '../core/services/firebase_service.dart';

class ActiveSessionProvider extends ChangeNotifier {
  final FirebaseService _firebaseService = FirebaseService();

  ActiveSessionModel? _activeSession;
  List<StopModel> _sessionStops = [];
  bool _isLoading = false;
  String? _error;

  ActiveSessionModel? get activeSession => _activeSession;
  List<StopModel> get sessionStops => _sessionStops;
  bool get isLoading => _isLoading;
  String? get error => _error;

  bool get isActive => _activeSession?.isActive ?? false;

  Future<void> startSession({
    required String userId,
    required String routeId,
    required List<StopModel> routeStops,
    List<String>? temporarySkippedStops,
  }) async {
    try {
      _isLoading = true;
      notifyListeners();

      final sessionId = await _firebaseService.createActiveSession(
        userId: userId,
        routeId: routeId,
        temporarySkippedStops: temporarySkippedStops,
      );

      // Local state'i güncelle
      _activeSession = ActiveSessionModel(
        id: sessionId,
        userId: userId,
        routeId: routeId,
        startTime: DateTime.now(),
        currentStopIndex: 0,
        completedStops: [],
        temporarySkippedStops: temporarySkippedStops ?? [],
        isActive: true,
      );

      _sessionStops = routeStops;

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> markStopAsPickedUp(String stopId) async {
    await _updateStopStatus(stopId, 'picked_up');
  }

  Future<void> markStopAsSkipped(String stopId) async {
    await _updateStopStatus(stopId, 'skipped');
  }

  Future<void> markStopAsCancelled(String stopId) async {
    await _updateStopStatus(stopId, 'cancelled');
  }

  Future<void> _updateStopStatus(String stopId, String status) async {
    if (_activeSession == null) return;

    try {
      await _firebaseService.updateStopStatus(
        _activeSession!.id,
        stopId,
        status,
      );

      // Local state güncelle
      final updatedCompletedStops = List<Map<String, dynamic>>.from(
        _activeSession!.completedStops,
      );
      updatedCompletedStops.add({
        'stopId': stopId,
        'status': status,
        'timestamp': DateTime.now().toIso8601String(),
      });

      // Stop modelini de güncellemek gerekebilir UI için
      final stopIndex = _sessionStops.indexWhere((s) => s.id == stopId);
      if (stopIndex != -1) {
        StopStatus newStatus;
        switch (status) {
          case 'picked_up':
            newStatus = StopStatus.pickedUp;
            break;
          case 'skipped':
            newStatus = StopStatus.skipped;
            break;
          case 'cancelled':
            newStatus = StopStatus.cancelled;
            break;
          default:
            newStatus = StopStatus.pending;
        }

        _sessionStops[stopIndex] = _sessionStops[stopIndex].copyWith(
          status: newStatus,
        );
      }

      _activeSession = ActiveSessionModel(
        id: _activeSession!.id,
        userId: _activeSession!.userId,
        routeId: _activeSession!.routeId,
        startTime: _activeSession!.startTime,
        currentStopIndex: _activeSession!.currentStopIndex + 1,
        completedStops: updatedCompletedStops,
        temporarySkippedStops: _activeSession!.temporarySkippedStops,
        isActive: _activeSession!.isActive,
      );

      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> endSession() async {
    if (_activeSession == null) return;

    try {
      _isLoading = true;
      notifyListeners();

      await _firebaseService.endSession(_activeSession!.id);

      _activeSession = null;
      _sessionStops = [];
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
