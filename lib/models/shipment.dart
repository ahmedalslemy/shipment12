// lib/models/shipment.dart

class Shipment {
  final String id;
  final String? customerId;
  final String? driverId;
  final String? originWarehouseId;
  final String destinationAddress;
  final double? destinationLat;
  final double? destinationLng;
  final String status; // 'pending', 'assigned', 'in_transit', 'delivered', 'cancelled'
  final DateTime? pickupDate;
  final DateTime? deliveryDate;
  final String itemDescription;
  final double weight;
  final double volume;
  final DateTime createdAt;

  const Shipment({
    required this.id,
    this.customerId,
    this.driverId,
    this.originWarehouseId,
    required this.destinationAddress,
    this.destinationLat,
    this.destinationLng,
    required this.status,
    this.pickupDate,
    this.deliveryDate,
    required this.itemDescription,
    required this.weight,
    required this.volume,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      if (customerId != null) 'customer_id': customerId,
      if (driverId != null) 'driver_id': driverId,
      if (originWarehouseId != null) 'origin_warehouse_id': originWarehouseId,
      'destination_address': destinationAddress,
      if (destinationLat != null) 'destination_lat': destinationLat,
      if (destinationLng != null) 'destination_lng': destinationLng,
      'status': status,
      if (pickupDate != null) 'pickup_date': pickupDate?.toIso8601String(),
      if (deliveryDate != null) 'delivery_date': deliveryDate?.toIso8601String(),
      'item_description': itemDescription,
      'weight': weight,
      'volume': volume,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Shipment.fromMap(Map<String, dynamic> map) {
    return Shipment(
      id: map['id'] as String,
      customerId: map['customer_id'] as String?,
      driverId: map['driver_id'] as String?,
      originWarehouseId: map['origin_warehouse_id'] as String?,
      destinationAddress: map['destination_address'] as String,
      destinationLat: (map['destination_lat'] as num?)?.toDouble(),
      destinationLng: (map['destination_lng'] as num?)?.toDouble(),
      status: map['status'] as String,
      pickupDate: map['pickup_date'] != null
          ? DateTime.parse(map['pickup_date'] as String)
          : null,
      deliveryDate: map['delivery_date'] != null
          ? DateTime.parse(map['delivery_date'] as String)
          : null,
      itemDescription: map['item_description'] as String,
      weight: (map['weight'] as num?)?.toDouble() ?? 0.0,
      volume: (map['volume'] as num?)?.toDouble() ?? 0.0,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  factory Shipment.fromJson(Map<String, dynamic> json) {
    return Shipment.fromMap(json);
  }

  bool get hasDestinationCoordinates => destinationLat != null && destinationLng != null;
}
