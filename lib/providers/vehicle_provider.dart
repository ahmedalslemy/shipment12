import 'package:flutter/material.dart';
import 'dart:async';
import '../models/vehicle.dart';
import '../services/vehicle_service.dart';

/// Manages vehicle fleet data state with service integration.
/// 
/// This provider integrates with VehicleService for:
/// - Real-time data synchronization via Supabase channels
/// - CRUD operations delegation to service layer
/// - Proper error handling and loading states
class VehicleProvider with ChangeNotifier {
  final VehicleService _vehicleService;
  
  List<Vehicle> _vehicles = [];
  bool _isLoading = false;
  String? _lastLocationError;
  
  // Real-time stream subscription
  StreamSubscription<List<Vehicle>>? _streamSubscription;

  /// Exposed state properties
  List<Vehicle> get vehicles => _vehicles;
  bool get isLoading => _isLoading;
  String? get lastLocationError => _lastLocationError;

  /// Constructor with service dependency injection
  VehicleProvider(this._vehicleService);

  /// Initialize data by fetching from service and subscribing to real-time updates
  Future<void> init() async {
    await _initializeData();
    await subscribeToRealtime();
  }

  // Initialization happens in constructor or via direct call
  // No initState() needed for ChangeNotifier

  /// Initialize data by fetching from service and subscribing to real-time updates
  Future<void> _initializeData() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final vehicles = await _vehicleService.getAllVehicles();
      _vehicles = vehicles;
    } catch (e) {
      // Log error but don't crash - UI can show empty state
      debugPrint('VehicleProvider initialization error: $e');
      _lastLocationError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Subscribe to real-time vehicle updates from Supabase
  Future<void> subscribeToRealtime() async {
    try {
      _streamSubscription?.cancel();
      _streamSubscription = _vehicleService.getVehiclesStream().listen(
        (vehicles) {
          _vehicles = vehicles;
          notifyListeners();
        },
        onError: (error) {
          debugPrint('VehicleProvider realtime subscription error: $error');
        },
        onDone: () {
          debugPrint('VehicleProvider realtime stream closed');
        },
      );
    } catch (e) {
      debugPrint('Failed to subscribe to vehicle realtime updates: $e');
    }
  }

  /// Add a new vehicle via service layer
  Future<void> add(Vehicle vehicle) async {
    try {
      await _vehicleService.createVehicle(vehicle);
      // Refresh list after creation
      final updatedVehicles = await _vehicleService.getAllVehicles();
      _vehicles = updatedVehicles;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to add vehicle: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Update an existing vehicle via service layer
  Future<void> updateVehicle(Vehicle updatedVehicle) async {
    try {
      final id = updatedVehicle.id;
      await _vehicleService.updateVehicle(id, updatedVehicle);
      final updatedVehicles = await _vehicleService.getAllVehicles();
      _vehicles = updatedVehicles;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update vehicle: $e');
      rethrow;
    }
  }

  /// Delete a vehicle via service layer
  Future<void> deleteVehicle(String id) async {
    try {
      await _vehicleService.deleteVehicle(id);
      // Refresh list after deletion
      final updatedVehicles = await _vehicleService.getAllVehicles();
      _vehicles = updatedVehicles;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to delete vehicle: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Get vehicle by ID from local state
  Vehicle? getVehicle(String id) {
    return _vehicles.firstWhere(
      (v) => v.id == id,
      orElse: () => throw Exception('Vehicle $id not found'),
    );
  }

  /// Get vehicle by ID from service (useful for fresh data)
  Future<Vehicle?> getVehicleFromService(String id) async {
    try {
      return await _vehicleService.getVehicleById(id);
    } catch (e) {
      debugPrint('Failed to get vehicle from service: $e');
      return null;
    }
  }

  /// Assign a driver to a vehicle via service layer
  Future<void> assignDriverToVehicle(String vehicleId, String driverId) async {
    try {
      await _vehicleService.assignDriverToVehicle(vehicleId, driverId);
      // Refresh list
      final updatedVehicles = await _vehicleService.getAllVehicles();
      _vehicles = updatedVehicles;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to assign driver to vehicle: $e');
      rethrow;
    }
  }

  /// Update vehicle status via service layer
  Future<void> updateVehicleStatus(String vehicleId, String status) async {
    try {
      await _vehicleService.updateVehicleStatus(vehicleId, status);
      // Refresh list
      final updatedVehicles = await _vehicleService.getAllVehicles();
      _vehicles = updatedVehicles;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update vehicle status: $e');
      rethrow;
    }
  }

  @override
  void dispose() {
    // Clean up real-time subscription to prevent memory leaks
    _streamSubscription?.cancel();
    super.dispose();
  }
}
