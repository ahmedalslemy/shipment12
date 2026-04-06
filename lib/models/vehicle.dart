// lib/models/vehicle.dart

class Vehicle {
  final String id;
  final String? driverId;
  final String licensePlate;
  final String make;
  final String model;
  final int capacity;
  final String currentLocation; // 'latitude,longitude' string
  final String status; // 'available', 'en_route', 'maintenance'
  final DateTime createdAt;

  const Vehicle({
    required this.id,
    this.driverId,
    required this.licensePlate,
    required this.make,
    required this.model,
    required this.capacity,
    required this.currentLocation,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      if (driverId != null) 'driver_id': driverId,
      'license_plate': licensePlate,
      'make': make,
      'model': model,
      'capacity': capacity,
      'current_location': currentLocation,
      'status': status,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory Vehicle.fromMap(Map<String, dynamic> map) {
    return Vehicle(
      id: map['id'] as String,
      driverId: map['driver_id'] as String?,
      licensePlate: map['license_plate'] as String,
      make: map['make'] as String,
      model: map['model'] as String,
      capacity: map['capacity'] as int,
      currentLocation: map['current_location'] as String,
      status: map['status'] as String,
      createdAt: DateTime.parse(map['created_at'] as String),
    );
  }

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle.fromMap(json);
  }
}
