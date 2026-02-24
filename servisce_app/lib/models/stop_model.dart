import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'student_model.dart';

enum StopStatus { pending, pickedUp, skipped, cancelled }

class StopModel {
  final String id;
  final String routeId;
  final int order;
  final LatLng location;
  final String locationName;
  final List<StudentModel> students;
  final StopStatus status;
  final DateTime? completedAt;

  StopModel({
    required this.id,
    required this.routeId,
    required this.order,
    required this.location,
    required this.locationName,
    required this.students,
    this.status = StopStatus.pending,
    this.completedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'stopId': id,
      'routeId': routeId,
      'order': order,
      'location': {
        'latitude': location.latitude,
        'longitude': location.longitude,
        'address': locationName,
      },
      'students': students.map((x) => x.toMap()).toList(),
      'status': status.name,
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory StopModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    final locData = data['location'] as Map<String, dynamic>;

    return StopModel(
      id: data['stopId'] ?? '',
      routeId: data['routeId'] ?? '',
      order: data['order'] ?? 0,
      location: LatLng(locData['latitude'], locData['longitude']),
      locationName: locData['address'] ?? '',
      students: List<StudentModel>.from(
        (data['students'] ?? []).map((x) => StudentModel.fromMap(x)),
      ),
      status: StopStatus.values.firstWhere(
        (e) => e.name == (data['status'] ?? 'pending'),
        orElse: () => StopStatus.pending,
      ),
      completedAt: data['completedAt'] != null
          ? DateTime.parse(data['completedAt'])
          : null,
    );
  }

  StopModel copyWith({
    String? id,
    String? routeId,
    int? order,
    LatLng? location,
    String? locationName,
    List<StudentModel>? students,
    StopStatus? status,
    DateTime? completedAt,
  }) {
    return StopModel(
      id: id ?? this.id,
      routeId: routeId ?? this.routeId,
      order: order ?? this.order,
      location: location ?? this.location,
      locationName: locationName ?? this.locationName,
      students: students ?? this.students,
      status: status ?? this.status,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
