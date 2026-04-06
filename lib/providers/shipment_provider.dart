import 'dart:async';
import 'package:flutter/material.dart';
import '../models/shipment.dart';
import '../services/shipment_service.dart';

/// Manages shipment data state with service integration.
/// 
/// This provider integrates with ShipmentService for:
/// - Real-time data synchronization via Supabase channels
/// - CRUD operations delegation to service layer
/// - Proper error handling and loading states
class ShipmentProvider with ChangeNotifier {
  final ShipmentService _shipmentService;
  
  List<Shipment> _shipments = [];
  bool _isLoading = false;
  String? _lastStatusError;
  
  // Real-time stream subscription
  StreamSubscription<List<Shipment>>? _streamSubscription;

  /// Exposed state properties
  List<Shipment> get shipments => _shipments;
  bool get isLoading => _isLoading;
  String? get lastStatusError => _lastStatusError;

  /// Constructor with service dependency injection
  ShipmentProvider(this._shipmentService);

  @override
  void dispose() {
    // Clean up real-time subscription to prevent memory leaks
    _streamSubscription?.cancel();
    super.dispose();
  }

  /// Initialize data by fetching from service and subscribing to real-time updates
  Future<void> _initializeData() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final shipments = await _shipmentService.getAllShipments();
      _shipments = shipments;
    } catch (e) {
      // Log error but don't crash - UI can show empty state
      debugPrint('ShipmentProvider initialization error: $e');
      _lastStatusError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Subscribe to real-time shipment updates from Supabase
  Future<void> subscribeToRealtime() async {
    try {
      _streamSubscription?.cancel();
      _streamSubscription = _shipmentService.getShipmentsStream().listen(
        (shipments) {
          _shipments = shipments;
          notifyListeners();
        },
        onError: (error) {
          debugPrint('ShipmentProvider realtime subscription error: $error');
        },
        onDone: () {
          debugPrint('ShipmentProvider realtime stream closed');
        },
      );
    } catch (e) {
      debugPrint('Failed to subscribe to shipment realtime updates: $e');
    }
  }

  /// Add a new shipment via service layer
  Future<void> add(Shipment shipment) async {
    try {
      await _shipmentService.createShipment(shipment);
      // Refresh list after creation
      final updatedShipments = await _shipmentService.getAllShipments();
      _shipments = updatedShipments;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to add shipment: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Update an existing shipment via service layer
  Future<void> updateShipment(Shipment updatedShipment) async {
    try {
      await _shipmentService.updateShipment(updatedShipment.id, updatedShipment);
      // Refresh list after update
      final updatedShipments = await _shipmentService.getAllShipments();
      _shipments = updatedShipments;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update shipment: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Delete a shipment via service layer
  Future<void> deleteShipment(String id) async {
    try {
      await _shipmentService.deleteShipment(id);
      // Refresh list after deletion
      final updatedShipments = await _shipmentService.getAllShipments();
      _shipments = updatedShipments;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to delete shipment: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Get shipment by ID from local state
  Shipment? getShipment(String id) {
    return _shipments.firstWhere(
      (s) => s.id == id,
      orElse: () => throw Exception('Shipment $id not found'),
    );
  }

  /// Get shipment by ID from service (useful for fresh data)
  Future<Shipment?> getShipmentFromService(String id) async {
    try {
      return await _shipmentService.getShipmentById(id);
    } catch (e) {
      debugPrint('Failed to get shipment from service: $e');
      return null;
    }
  }

  /// Get shipments by status from local state
  List<Shipment> getByStatus(String status) {
    return _shipments.where((s) => s.status == status).toList();
  }

  /// Get shipments by driver ID from local state
  List<Shipment> getByDriverId(String driverId) {
    return _shipments.where((s) => s.driverId == driverId).toList();
  }

  /// Update shipment status via service layer
  Future<void> updateShipmentStatus(String shipmentId, String status) async {
    try {
      await _shipmentService.updateShipmentStatus(shipmentId, status);
      // Refresh list
      final updatedShipments = await _shipmentService.getAllShipments();
      _shipments = updatedShipments;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update shipment status: $e');
      rethrow;
    }
  }

  /// Filter shipments by status from local state
  List<Shipment> filterShipmentsByStatus(String status) {
    return _shipments.where((s) => s.status == status).toList();
  }

  /// Initialize on first use (alternative to initState for ChangeNotifier)
  Future<void> init() async {
    await _initializeData();
    await subscribeToRealtime();
  }
}
