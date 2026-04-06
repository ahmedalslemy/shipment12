// lib/models/invoice.dart

class Invoice {
  final String id;
  final String customerId;
  final String? shipmentId;
  final double amount;
  final double taxAmount;
  final double totalAmount;
  final String status;
  final DateTime? dueDate;
  final DateTime? paidAt;
  final String? description;
  final DateTime createdAt;

  const Invoice({
    required this.id,
    required this.customerId,
    this.shipmentId,
    required this.amount,
    this.taxAmount = 0,
    required this.totalAmount,
    required this.status,
    this.dueDate,
    this.paidAt,
    this.description,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'customer_id': customerId,
      if (shipmentId != null) 'shipment_id': shipmentId,
      'amount': amount,
      'tax_amount': taxAmount,
      'total_amount': totalAmount,
      'status': status,
      if (dueDate != null) 'due_date': dueDate?.toIso8601String(),
      if (paidAt != null) 'paid_at': paidAt?.toIso8601String(),
      if (description != null) 'description': description,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Invoice.fromMap(Map<String, dynamic> map) {
    return Invoice(
      id: map['id'] as String,
      customerId: map['customer_id'] as String,
      shipmentId: map['shipment_id'] as String?,
      amount: (map['amount'] as num?)?.toDouble() ?? 0,
      taxAmount: (map['tax_amount'] as num?)?.toDouble() ?? 0,
      totalAmount: (map['total_amount'] as num?)?.toDouble() ?? 0,
      status: map['status'] as String,
      dueDate: map['due_date'] != null ? DateTime.parse(map['due_date'] as String) : null,
      paidAt: map['paid_at'] != null ? DateTime.parse(map['paid_at'] as String) : null,
      description: map['description'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  factory Invoice.fromJson(Map<String, dynamic> json) {
    return Invoice.fromMap(json);
  }

  bool get isPaid => status == 'paid';
  bool get isOverdue => status == 'pending' && dueDate != null && dueDate!.isBefore(DateTime.now());
}