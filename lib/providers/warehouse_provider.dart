import 'dart:async';
import 'package:flutter/material.dart';
import '../models/warehouse.dart';
import '../services/warehouse_service.dart';

/// Manages warehouse/inventory data state with service integration.
/// 
/// This provider integrates with WarehouseService for:
/// - Real-time data synchronization via Supabase channels
/// - CRUD operations delegation to service layer
/// - Proper error handling and loading states
class WarehouseProvider with ChangeNotifier {
  final WarehouseService _warehouseService;
  
  List<Warehouse> _warehouses = [];
  bool _isLoading = false;
  int? _lastOccupancyError;
  
  // Real-time stream subscription
  StreamSubscription<List<Warehouse>>? _streamSubscription;

  /// Exposed state properties
  List<Warehouse> get warehouses => _warehouses;
  bool get isLoading => _isLoading;
  int? get lastOccupancyError => _lastOccupancyError;
  String? get lastError => _lastError;
  
  String? _lastError;

  /// Constructor with service dependency injection
  WarehouseProvider(this._warehouseService);

  @override
  void dispose() {
    // Clean up real-time subscription to prevent memory leaks
    _streamSubscription?.cancel();
    super.dispose();
  }

  /// Initialize data by fetching from service and subscribing to real-time updates
  Future<void> _initializeData() async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    
    try {
      final warehouses = await _warehouseService.getAllWarehouses();
      _warehouses = warehouses;
    } catch (e) {
      // Log error but don't crash - UI can show empty state
      debugPrint('WarehouseProvider initialization error: $e');
      _lastError = e.toString();
      _lastOccupancyError = e.hashCode;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Subscribe to real-time warehouse updates from Supabase
  Future<void> subscribeToRealtime() async {
    try {
      _streamSubscription?.cancel();
      _streamSubscription = _warehouseService.getWarehousesStream().listen(
        (warehouses) {
          _warehouses = warehouses;
          notifyListeners();
        },
        onError: (error) {
          debugPrint('WarehouseProvider realtime subscription error: $error');
        },
        onDone: () {
          debugPrint('WarehouseProvider realtime stream closed');
        },
      );
    } catch (e) {
      debugPrint('Failed to subscribe to warehouse realtime updates: $e');
    }
  }

  /// Add a new warehouse via service layer
  Future<void> add(Warehouse warehouse) async {
    try {
      await _warehouseService.createWarehouse(warehouse);
      // Refresh list after creation
      final updatedWarehouses = await _warehouseService.getAllWarehouses();
      _warehouses = updatedWarehouses;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to add warehouse: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Update an existing warehouse via service layer
  Future<void> updateWarehouse(Warehouse updatedWarehouse) async {
    try {
      await _warehouseService.updateWarehouse(updatedWarehouse.id, updatedWarehouse);
      // Refresh list after update
      final updatedWarehouses = await _warehouseService.getAllWarehouses();
      _warehouses = updatedWarehouses;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update warehouse: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Delete a warehouse via service layer
  Future<void> deleteWarehouse(String id) async {
    try {
      await _warehouseService.deleteWarehouse(id);
      // Refresh list after deletion
      final updatedWarehouses = await _warehouseService.getAllWarehouses();
      _warehouses = updatedWarehouses;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to delete warehouse: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Get warehouse by ID from local state
  Warehouse? getWarehouse(String id) {
    return _warehouses.firstWhere(
      (w) => w.id == id,
      orElse: () => throw Exception('Warehouse $id not found'),
    );
  }

  /// Get warehouse by ID from service (useful for fresh data)
  Future<Warehouse?> getWarehouseFromService(String id) async {
    try {
      return await _warehouseService.getWarehouseById(id);
    } catch (e) {
      debugPrint('Failed to get warehouse from service: $e');
      return null;
    }
  }

  /// Update warehouse occupancy via service layer
  Future<void> updateWarehouseOccupancy(String warehouseId, int occupancy) async {
    try {
      await _warehouseService.updateWarehouseOccupancy(warehouseId, occupancy);
      // Refresh list
      final updatedWarehouses = await _warehouseService.getAllWarehouses();
      _warehouses = updatedWarehouses;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update warehouse occupancy: $e');
      rethrow;
    }
  }

  /// Initialize on first use (alternative to initState for ChangeNotifier)
  Future<void> init() async {
    await _initializeData();
    await subscribeToRealtime();
  }

  /// Load warehouses (for manual refresh)
  Future<void> loadWarehouses() async {
    await _initializeData();
  }
}
