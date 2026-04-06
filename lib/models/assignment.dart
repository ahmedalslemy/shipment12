// lib/models/assignment.dart

class Assignment {
  final String id;
  final String shipmentId;
  final String driverId;
  final DateTime assignmentDate;
  final String status; // 'pending', 'accepted', 'rejected', 'completed'
  final DateTime createdAt;

  const Assignment({
    required this.id,
    required this.shipmentId,
    required this.driverId,
    required this.assignmentDate,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'shipment_id': shipmentId,
      'driver_id': driverId,
      'assignment_date': assignmentDate.toIso8601String(),
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Assignment.fromMap(Map<String, dynamic> map) {
    return Assignment(
      id: map['id'] as String,
      shipmentId: map['shipment_id'] as String,
      driverId: map['driver_id'] as String,
      assignmentDate: DateTime.parse(map['assignment_date'] as String),
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  factory Assignment.fromJson(Map<String, dynamic> json) {
    return Assignment.fromMap(json);
  }
}
