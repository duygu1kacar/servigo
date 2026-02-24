class StudentModel {
  final String id;
  final String name;
  final String phone;

  StudentModel({required this.id, required this.name, required this.phone});

  Map<String, dynamic> toMap() {
    return {'studentId': id, 'name': name, 'phone': phone};
  }

  factory StudentModel.fromMap(Map<String, dynamic> map) {
    return StudentModel(
      id: map['studentId'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
    );
  }
}
