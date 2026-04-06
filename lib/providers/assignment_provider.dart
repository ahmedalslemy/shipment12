import 'dart:async';
import 'package:flutter/material.dart';
import '../models/assignment.dart';
import '../services/assignment_service.dart';

/// Manages assignment data state with service integration.
/// 
/// This provider integrates with AssignmentService for:
/// - Real-time data synchronization via Supabase channels
/// - CRUD operations delegation to service layer
/// - Proper error handling and loading states
class AssignmentProvider with ChangeNotifier {
  final AssignmentService _assignmentService;
  
  List<Assignment> _assignments = [];
  bool _isLoading = false;
  String? _lastStatusError;
  
  // Real-time stream subscription
  StreamSubscription<List<Assignment>>? _streamSubscription;

  /// Exposed state properties
  List<Assignment> get assignments => _assignments;
  bool get isLoading => _isLoading;
  String? get lastStatusError => _lastStatusError;

  /// Constructor with service dependency injection
  AssignmentProvider(this._assignmentService);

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
      final assignments = await _assignmentService.getAllAssignments();
      _assignments = assignments;
    } catch (e) {
      // Log error but don't crash - UI can show empty state
      debugPrint('AssignmentProvider initialization error: $e');
      _lastStatusError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Subscribe to real-time assignment updates from Supabase
  Future<void> subscribeToRealtime() async {
    try {
      _streamSubscription?.cancel();
      _streamSubscription = _assignmentService.getAssignmentsStream().listen(
        (assignments) {
          _assignments = assignments;
          notifyListeners();
        },
        onError: (error) {
          debugPrint('AssignmentProvider realtime subscription error: $error');
        },
        onDone: () {
          debugPrint('AssignmentProvider realtime stream closed');
        },
      );
    } catch (e) {
      debugPrint('Failed to subscribe to assignment realtime updates: $e');
    }
  }

  /// Add a new assignment via service layer
  Future<void> add(Assignment assignment) async {
    try {
      await _assignmentService.createAssignment(assignment);
      // Refresh list after creation
      final updatedAssignments = await _assignmentService.getAllAssignments();
      _assignments = updatedAssignments;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to add assignment: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Update an existing assignment via service layer
  Future<void> updateAssignment(String id, Assignment updatedAssignment) async {
    try {
      await _assignmentService.updateAssignment(id, updatedAssignment);
      // Refresh list after update
      final updatedAssignments = await _assignmentService.getAllAssignments();
      _assignments = updatedAssignments;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to update assignment: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Delete an assignment via service layer
  Future<void> deleteAssignment(String id) async {
    try {
      await _assignmentService.deleteAssignment(id);
      // Refresh list after deletion
      final updatedAssignments = await _assignmentService.getAllAssignments();
      _assignments = updatedAssignments;
      notifyListeners();
    } catch (e) {
      debugPrint('Failed to delete assignment: $e');
      rethrow; // Let caller handle the error
    }
  }

  /// Get assignment by ID from local state
  Assignment? getAssignment(String id) {
    return _assignments.firstWhere(
      (a) => a.id == id,
      orElse: () => throw Exception('Assignment $id not found'),
    );
  }

  /// Get assignment by ID from service (useful for fresh data)
  Future<Assignment?> getAssignmentFromService(String id) async {
    try {
      return await _assignmentService.getAssignmentById(id);
    } catch (e) {
      debugPrint('Failed to get assignment from service: $e');
      return null;
    }
  }

  /// Get assignments by status from local state
  List<Assignment> getByStatus(String status) {
    return _assignments.where((a) => a.status == status).toList();
  }

  /// Get assignments for driver by ID from local state
  List<Assignment> getByDriverId(String driverId) {
    return _assignments.where((a) => a.driverId == driverId).toList();
  }

  /// Get assignments for shipment by ID from local state
  List<Assignment> getByShipmentId(String shipmentId) {
    return _assignments.where((a) => a.shipmentId == shipmentId).toList();
  }

  /// Filter assignments by status from local state
  List<Assignment> filterAssignmentsByStatus(String status) {
    return _assignments.where((a) => a.status == status).toList();
  }

  /// Get driver assignments from local state
  List<Assignment> getDriverAssignments(String driverId) {
    return _assignments.where((a) => a.driverId == driverId).toList();
  }

  /// Initialize on first use (alternative to initState for ChangeNotifier)
  Future<void> init() async {
    await _initializeData();
    await subscribeToRealtime();
  }
}
