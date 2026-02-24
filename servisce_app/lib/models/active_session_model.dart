import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class ActiveSessionModel {
  final String id;
  final String userId;
  final String routeId;
  final DateTime startTime;
  final DateTime? endTime;
  final int currentStopIndex;
  final List<Map<String, dynamic>> completedStops;
  final List<String> temporarySkippedStops;
  final LatLng? lastLocation;
  final DateTime? lastLocationTime;
  final bool isActive;
  final int totalDistanceTraveled;

  ActiveSessionModel({
    required this.id,
    required this.userId,
    required this.routeId,
    required this.startTime,
    this.endTime,
    required this.currentStopIndex,
    required this.completedStops,
    required this.temporarySkippedStops,
    this.lastLocation,
    this.lastLocationTime,
    required this.isActive,
    this.totalDistanceTraveled = 0,
  });

  Map<String, dynamic> toMap() {
    return {
      'sessionId': id,
      'userId': userId,
      'routeId': routeId,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'currentStopIndex': currentStopIndex,
      'completedStops': completedStops,
      'temporarySkippedStops': temporarySkippedStops,
      'lastLocation': lastLocation != null
          ? {
              'latitude': lastLocation!.latitude,
              'longitude': lastLocation!.longitude,
              'timestamp': lastLocationTime?.toIso8601String(),
            }
          : null,
      'isActive': isActive,
      'totalDistanceTraveled': totalDistanceTraveled,
    };
  }

  factory ActiveSessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final lastLocData = data['lastLocation'] as Map<String, dynamic>?;

    return ActiveSessionModel(
      id: data['sessionId'] ?? '',
      userId: data['userId'] ?? '',
      routeId: data['routeId'] ?? '',
      startTime: DateTime.parse(data['startTime']),
      endTime: data['endTime'] != null ? DateTime.parse(data['endTime']) : null,
      currentStopIndex: data['currentStopIndex'] ?? 0,
      completedStops: List<Map<String, dynamic>>.from(
        data['completedStops'] ?? [],
      ),
      temporarySkippedStops: List<String>.from(
        data['temporarySkippedStops'] ?? [],
      ),
      lastLocation: lastLocData != null
          ? LatLng(lastLocData['latitude'], lastLocData['longitude'])
          : null,
      lastLocationTime: lastLocData?['timestamp'] != null
          ? DateTime.parse(lastLocData!['timestamp'])
          : null,
      isActive: data['isActive'] ?? false,
      totalDistanceTraveled: data['totalDistanceTraveled'] ?? 0,
    );
  }
}
