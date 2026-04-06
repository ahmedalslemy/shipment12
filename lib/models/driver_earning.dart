// lib/models/driver_earning.dart

class DriverEarning {
  final String id;
  final String driverId;
  final String assignmentId;
  final double amount;
  final double bonus;
  final double deductions;
  final double totalAmount;
  final String status;
  final DateTime? paymentDate;
  final DateTime createdAt;

  const DriverEarning({
    required this.id,
    required this.driverId,
    required this.assignmentId,
    required this.amount,
    this.bonus = 0,
    this.deductions = 0,
    required this.totalAmount,
    required this.status,
    this.paymentDate,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'driver_id': driverId,
      'assignment_id': assignmentId,
      'amount': amount,
      'bonus': bonus,
      'deductions': deductions,
      'total_amount': totalAmount,
      'status': status,
      if (paymentDate != null) 'payment_date': paymentDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory DriverEarning.fromMap(Map<String, dynamic> map) {
    return DriverEarning(
      id: map['id'] as String,
      driverId: map['driver_id'] as String,
      assignmentId: map['assignment_id'] as String,
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      bonus: (map['bonus'] as num?)?.toDouble() ?? 0,
      deductions: (map['deductions'] as num?)?.toDouble() ?? 0,
      totalAmount: (map['total_amount'] as num?)?.toDouble() ?? 0,
      status: map['status'] as String,
      paymentDate: map['payment_date'] != null ? DateTime.parse(map['payment_date'] as String) : null,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  factory DriverEarning.fromJson(Map<String, dynamic> json) {
    return DriverEarning.fromMap(json);
  }

  bool get isPaid => status == 'paid';
  bool get isPending => status == 'pending';
}