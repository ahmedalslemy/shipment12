// lib/models/warehouse.dart

class Warehouse {
  final String id;
  final String name;
  final String address;
  final double? latitude;
  final double? longitude;
  final int capacity;
  final int currentOccupancy;
  final bool isActive;
  final DateTime createdAt;

  const Warehouse({
    required this.id,
    required this.name,
    required this.address,
    this.latitude,
    this.longitude,
    required this.capacity,
    required this.currentOccupancy,
    this.isActive = true,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
      'capacity': capacity,
      'current_occupancy': currentOccupancy,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Warehouse.fromMap(Map<String, dynamic> map) {
    return Warehouse(
      id: map['id'] as String,
      name: map['name'] as String,
      address: map['address'] as String,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
      capacity: map['capacity'] as int,
      currentOccupancy: map['current_occupancy'] != null
          ? map['current_occupancy'] as int
          : 0,
      isActive: true,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  factory Warehouse.fromJson(Map<String, dynamic> json) {
    return Warehouse.fromMap(json);
  }

  double get occupancyPercentage {
    if (capacity == 0) return 0;
    return (currentOccupancy / capacity) * 100;
  }

  bool get isLowStock => occupancyPercentage > 90;

  bool get hasCoordinates => latitude != null && longitude != null;
}
