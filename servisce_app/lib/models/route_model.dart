import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

enum RouteType { morning, evening }

class RouteModel {
  final String id;
  final String userId;
  final String name;
  final RouteType type;
  final LatLng startLocation;
  final String startLocationAddress;
  final LatLng endLocation;
  final String endLocationAddress;
  final bool isDefault;
  final int order;
  final int totalDistanceMeters;
  final int estimatedDurationMinutes;
  final DateTime createdAt;
  final DateTime updatedAt;

  RouteModel({
    required this.id,
    required this.userId,
    required this.name,
    required this.type,
    required this.startLocation,
    required this.startLocationAddress,
    required this.endLocation,
    required this.endLocationAddress,
    this.isDefault = false,
    required this.order,
    this.totalDistanceMeters = 0,
    this.estimatedDurationMinutes = 0,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'routeId': id,
      'userId': userId,
      'name': name,
      'type': type.name,
      'startLocation': {
        'latitude': startLocation.latitude,
        'longitude': startLocation.longitude,
        'address': startLocationAddress,
      },
      'endLocation': {
        'latitude': endLocation.latitude,
        'longitude': endLocation.longitude,
        'address': endLocationAddress,
      },
      'isDefault': isDefault,
      'order': order,
      'totalDistance': totalDistanceMeters,
      'estimatedDuration': estimatedDurationMinutes,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory RouteModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final startLoc = data['startLocation'] as Map<String, dynamic>;
    final endLoc = data['endLocation'] as Map<String, dynamic>;

    return RouteModel(
      id: data['routeId'] ?? '',
      userId: data['userId'] ?? '',
      name: data['name'] ?? '',
      type: RouteType.values.firstWhere(
        (e) => e.name == (data['type'] ?? 'morning'),
        orElse: () => RouteType.morning,
      ),
      startLocation: LatLng(startLoc['latitude'], startLoc['longitude']),
      startLocationAddress: startLoc['address'] ?? '',
      endLocation: LatLng(endLoc['latitude'], endLoc['longitude']),
      endLocationAddress: endLoc['address'] ?? '',
      isDefault: data['isDefault'] ?? false,
      order: data['order'] ?? 0,
      totalDistanceMeters: data['totalDistance'] ?? 0,
      estimatedDurationMinutes: data['estimatedDuration'] ?? 0,
      createdAt: DateTime.parse(data['createdAt']),
      updatedAt: DateTime.parse(data['updatedAt']),
    );
  }
}
