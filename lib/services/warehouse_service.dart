// lib/services/warehouse_service.dart

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/warehouse.dart';
import './supabase_service.dart';

class WarehouseService {
  // Use admin client to bypass RLS for admin screens
  SupabaseClient get _supabase => SupabaseService.adminClient;

  Future<List<Warehouse>> getAllWarehouses() async {
    try {
      final currentUser = SupabaseService.client.auth.currentUser;
      debugPrint('WarehouseService - Current user: ${currentUser?.email ?? 'none'}');
      
      final response = await _supabase
          .from('warehouses')
          .select('id, name, address, capacity, current_occupancy, created_at');
      
      final warehouses = (response as List).map((json) => Warehouse.fromJson(json)).toList();
      debugPrint('WarehouseService - Got ${warehouses.length} warehouses');
      
      return warehouses;
    } catch (e) {
      debugPrint('Get all warehouses error: $e');
      rethrow;
    }
  }

  Future<List<Warehouse>> getWarehouses() async => getAllWarehouses();

  Future<Warehouse?> getWarehouseById(String id) async {
    try {
      final response = await _supabase.from('warehouses').select('*').eq('id', id).single();
      return Warehouse.fromJson(response);
    } catch (e) {
      print('Get warehouse by ID error: $e');
      return null;
    }
  }

  Future<Warehouse?> createWarehouse(Warehouse warehouse) async {
    try {
      await _supabase.from('warehouses').insert({
        'name': warehouse.name,
        'address': warehouse.address,
        'capacity': warehouse.capacity,
        'current_occupancy': warehouse.currentOccupancy,
      });
      return null;
    } catch (e) {
      print('Create warehouse error: $e');
      return null;
    }
  }

  Future<Warehouse?> updateWarehouse(String id, Warehouse updatedWarehouse) async {
    try {
      await _supabase.from('warehouses').update({
        'name': updatedWarehouse.name,
        'address': updatedWarehouse.address,
        'capacity': updatedWarehouse.capacity,
        'current_occupancy': updatedWarehouse.currentOccupancy,
      }).eq('id', id);
      return await getWarehouseById(id);
    } catch (e) {
      print('Update warehouse error: $e');
      return null;
    }
  }

  Future<void> deleteWarehouse(String id) async {
    try {
      await _supabase.from('warehouses').delete().eq('id', id);
    } catch (e) {
      print('Delete warehouse error: $e');
    }
  }

  // Real-time subscription for warehouse updates
  Stream<List<Warehouse>> getWarehousesStream() {
    return _supabase
        .from('warehouses')
        .stream(primaryKey: ['id'])
        .map((data) => data.map((json) => Warehouse.fromJson(json)).toList());
  }

  Future<Warehouse?> updateWarehouseOccupancy(String id, int occupancy) async {
    try {
      await _supabase.from('warehouses').update({'current_occupancy': occupancy}).eq('id', id);
      return await getWarehouseById(id);
    } catch (e) {
      print('Update warehouse occupancy error: $e');
      return null;
    }
  }
}
