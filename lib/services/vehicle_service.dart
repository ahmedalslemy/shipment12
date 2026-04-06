// lib/services/vehicle_service.dart

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/vehicle.dart';
import './supabase_service.dart';

class VehicleService {
  // Use admin client to bypass RLS for admin screens
  SupabaseClient get _supabase => SupabaseService.adminClient;

  Future<List<Vehicle>> getAllVehicles() async {
    try {
      final currentUser = SupabaseService.client.auth.currentUser;
      debugPrint('VehicleService - Current user: ${currentUser?.email ?? 'none'}');
      
      final response = await _supabase
          .from('vehicles')
          .select('id, driver_id, license_plate, make, model, capacity, current_location, status, created_at');
      
      final vehicles = (response as List).map((json) => Vehicle.fromJson(json)).toList();
      debugPrint('VehicleService - Got ${vehicles.length} vehicles');
      
      return vehicles;
    } catch (e) {
      debugPrint('Get all vehicles error: $e');
      rethrow;
    }
  }

  Future<List<Vehicle>> getVehicles() async => getAllVehicles();

  Future<Vehicle?> getVehicleById(String id) async {
    try {
      final response = await _supabase.from('vehicles').select('*').eq('id', id).single();
      return Vehicle.fromJson(response);
    } catch (e) {
      print('Get vehicle by ID error: $e');
      return null;
    }
  }

  Future<Vehicle?> createVehicle(Vehicle vehicle) async {
    try {
      await _supabase.from('vehicles').insert({
        'driver_id': vehicle.driverId,
        'license_plate': vehicle.licensePlate,
        'make': vehicle.make,
        'model': vehicle.model,
        'capacity': vehicle.capacity,
        'current_location': vehicle.currentLocation,
        'status': vehicle.status,
      });
      return null;
    } catch (e) {
      print('Create vehicle error: $e');
      return null;
    }
  }

  Future<Vehicle?> updateVehicle(String id, Vehicle updatedVehicle) async {
    try {
      await _supabase.from('vehicles').update({
        'driver_id': updatedVehicle.driverId,
        'license_plate': updatedVehicle.licensePlate,
        'make': updatedVehicle.make,
        'model': updatedVehicle.model,
        'capacity': updatedVehicle.capacity,
        'current_location': updatedVehicle.currentLocation,
        'status': updatedVehicle.status,
      }).eq('id', id);
      return await getVehicleById(id);
    } catch (e) {
      print('Update vehicle error: $e');
      return null;
    }
  }

  Future<void> deleteVehicle(String id) async {
    try {
      await _supabase.from('vehicles').delete().eq('id', id);
    } catch (e) {
      print('Delete vehicle error: $e');
    }
  }

  // Real-time subscription for vehicle updates
  Stream<List<Vehicle>> getVehiclesStream() {
    return _supabase
        .from('vehicles')
        .stream(primaryKey: ['id'])
        .map((data) => data.map((json) => Vehicle.fromJson(json)).toList());
  }

  Future<Vehicle?> assignDriverToVehicle(String vehicleId, String driverId) async {
    try {
      await _supabase.from('vehicles').update({'driver_id': driverId}).eq('id', vehicleId);
      return await getVehicleById(vehicleId);
    } catch (e) {
      print('Assign driver to vehicle error: $e');
      return null;
    }
  }

  Future<Vehicle?> updateVehicleStatus(String id, String status) async {
    try {
      await _supabase.from('vehicles').update({'status': status}).eq('id', id);
      return await getVehicleById(id);
    } catch (e) {
      print('Update vehicle status error: $e');
      return null;
    }
  }
}
