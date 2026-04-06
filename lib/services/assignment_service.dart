// lib/services/assignment_service.dart

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/assignment.dart';
import './supabase_service.dart';

class AssignmentService {
  // Use admin client to bypass RLS for admin screens
  SupabaseClient get _supabase {
    final client = SupabaseService.adminClient;
    debugPrint('AssignmentService - Got admin client: ${client.hashCode}');
    return client;
  }

  Future<List<Assignment>> getAllAssignments() async {
    try {
      final currentUser = SupabaseService.client.auth.currentUser;
      debugPrint('AssignmentService - Current user: ${currentUser?.email ?? 'none'}');
      debugPrint('AssignmentService - Using adminClient');
      
      final response = await _supabase
          .from('assignments')
          .select('id, shipment_id, driver_id, assignment_date, status, created_at');
      
      debugPrint('AssignmentService - Response: $response, length: ${(response as List).length}');
      
      final assignments = (response as List).map((json) => Assignment.fromJson(json)).toList();
      debugPrint('AssignmentService - Got ${assignments.length} assignments');
      
      return assignments;
    } catch (e) {
      debugPrint('Get all assignments error: $e');
      rethrow;
    }
  }

  Future<List<Assignment>> getAssignments() async => getAllAssignments();

  Future<Assignment?> getAssignmentById(String id) async {
    try {
      debugPrint('AssignmentService.getAssignmentById - id: $id');
      final response = await _supabase.from('assignments').select('*').eq('id', id).single();
      debugPrint('AssignmentService.getAssignmentById - response: $response');
      return Assignment.fromJson(response);
    } catch (e) {
      debugPrint('Get assignment by ID error: $e');
      return null;
    }
  }

  Future<Assignment?> getAssignmentByShipmentId(String shipmentId) async {
    try {
      if (shipmentId.isEmpty) return null;
      final response = await _supabase.from('assignments').select('*').eq('shipment_id', shipmentId);
      if (response.isEmpty) return null;
      return Assignment.fromJson(response.first);
    } catch (e) {
      print('Get assignment by shipment ID error: $e');
      return null;
    }
  }

  Future<Assignment?> createAssignment(Assignment assignment) async {
    try {
      debugPrint('AssignmentService.createAssignment - shipment: ${assignment.shipmentId}, driver: ${assignment.driverId}, status: ${assignment.status}');
      
      await _supabase.from('assignments').insert({
        'shipment_id': assignment.shipmentId,
        'driver_id': assignment.driverId,
        'assignment_date': assignment.assignmentDate.toIso8601String(),
        'status': assignment.status,
      });
      
      debugPrint('AssignmentService.createAssignment - inserted successfully');
      return assignment; // Return the created assignment
    } catch (e) {
      debugPrint('Create assignment error: $e');
      return null;
    }
  }

  Future<Assignment?> updateAssignment(String id, Assignment updatedAssignment) async {
    try {
      debugPrint('AssignmentService.updateAssignment - id: $id');
      debugPrint('AssignmentService.updateAssignment - status: ${updatedAssignment.status}');
      
      final result = await _supabase.from('assignments').update({
        'shipment_id': updatedAssignment.shipmentId,
        'driver_id': updatedAssignment.driverId,
        'assignment_date': updatedAssignment.assignmentDate.toIso8601String(),
        'status': updatedAssignment.status,
      }).eq('id', id);
      
      debugPrint('AssignmentService.updateAssignment - result: $result');
      return await getAssignmentById(id);
    } catch (e) {
      debugPrint('Update assignment error: $e');
      return null;
    }
  }

  Future<void> deleteAssignment(String id) async {
    try {
      debugPrint('AssignmentService.deleteAssignment - id: $id');
      await _supabase.from('assignments').delete().eq('id', id);
      debugPrint('AssignmentService.deleteAssignment - deleted successfully');
    } catch (e) {
      debugPrint('Delete assignment error: $e');
    }
  }

  // Real-time subscription for assignment updates
  Stream<List<Assignment>> getAssignmentsStream() {
    return _supabase
        .from('assignments')
        .stream(primaryKey: ['id'])
        .map((data) => data.map((json) => Assignment.fromJson(json)).toList());
  }

  Future<Assignment?> assignDriverToShipment(String shipmentId, String driverId, String status) async {
    try {
      await _supabase.from('assignments').insert({
        'shipment_id': shipmentId,
        'driver_id': driverId,
        'assignment_date': DateTime.now().toIso8601String(),
        'status': status,
      });
      return null;
    } catch (e) {
      print('Assign driver to shipment error: $e');
      return null;
    }
  }

  Future<List<Assignment>> filterAssignmentsByStatus(String status) async {
    try {
      final response = await _supabase.from('assignments').select('*').eq('status', status);
      return (response as List).map((json) => Assignment.fromJson(json)).toList();
    } catch (e) {
      print('Filter assignments by status error: $e');
      return [];
    }
  }

  Future<List<Assignment>> getDriverAssignments(String driverId) async {
    try {
      final response = await _supabase.from('assignments').select('*').eq('driver_id', driverId);
      return (response as List).map((json) => Assignment.fromJson(json)).toList();
    } catch (e) {
      print('Get driver assignments error: $e');
      return [];
    }
  }
}
