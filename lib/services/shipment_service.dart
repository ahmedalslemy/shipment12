// lib/services/shipment_service.dart

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/shipment.dart';
import './supabase_service.dart';

class ShipmentService {
  // Use admin client to bypass RLS for admin screens
  SupabaseClient get _supabase => SupabaseService.adminClient;

  Future<List<Shipment>> getAllShipments() async {
    try {
      final currentUser = SupabaseService.client.auth.currentUser;
      debugPrint('ShipmentService - Current user: ${currentUser?.email ?? 'none'}');
      
      final response = await _supabase
          .from('shipments')
          .select('id, customer_id, driver_id, origin_warehouse_id, destination_address, status, pickup_date, delivery_date, item_description, weight, volume, created_at');
      
      final shipments = (response as List).map((json) => Shipment.fromJson(json)).toList();
      debugPrint('ShipmentService - Got ${shipments.length} shipments');
      
      return shipments;
    } catch (e) {
      debugPrint('Get all shipments error: $e');
      rethrow;
    }
  }

  Future<List<Shipment>> getShipments() async => getAllShipments();

  Future<Shipment?> getShipmentById(String id) async {
    try {
      final response = await _supabase.from('shipments').select('*').eq('id', id).single();
      return Shipment.fromJson(response);
    } catch (e) {
      print('Get shipment by ID error: $e');
      return null;
    }
  }

  Future<Shipment?> getShipmentByCustomerId(String customerId) async {
    try {
      final response = await _supabase.from('shipments').select('*').eq('customer_id', customerId).single();
      return Shipment.fromJson(response);
    } catch (e) {
      print('Get shipment by customer ID error: $e');
      return null;
    }
  }

  Future<Shipment?> createShipment(Shipment shipment) async {
    try {
      await _supabase.from('shipments').insert({
        'customer_id': shipment.customerId,
        'driver_id': shipment.driverId,
        'origin_warehouse_id': shipment.originWarehouseId,
        'destination_address': shipment.destinationAddress,
        'status': shipment.status,
        'pickup_date': shipment.pickupDate,
        'delivery_date': shipment.deliveryDate,
        'item_description': shipment.itemDescription,
        'weight': shipment.weight,
        'volume': shipment.volume,
      });
      return null;
    } catch (e) {
      print('Create shipment error: $e');
      return null;
    }
  }

  Future<Shipment?> updateShipment(String id, Shipment updatedShipment) async {
    try {
      await _supabase.from('shipments').update({
        'customer_id': updatedShipment.customerId,
        'driver_id': updatedShipment.driverId,
        'origin_warehouse_id': updatedShipment.originWarehouseId,
        'destination_address': updatedShipment.destinationAddress,
        'status': updatedShipment.status,
        'pickup_date': updatedShipment.pickupDate,
        'delivery_date': updatedShipment.deliveryDate,
        'item_description': updatedShipment.itemDescription,
        'weight': updatedShipment.weight,
        'volume': updatedShipment.volume,
      }).eq('id', id);
      return await getShipmentById(id);
    } catch (e) {
      print('Update shipment error: $e');
      return null;
    }
  }

  Future<void> deleteShipment(String id) async {
    try {
      await _supabase.from('shipments').delete().eq('id', id);
    } catch (e) {
      print('Delete shipment error: $e');
    }
  }

  // Real-time subscription for shipment updates
  Stream<List<Shipment>> getShipmentsStream() {
    return _supabase
        .from('shipments')
        .stream(primaryKey: ['id'])
        .map((data) => data.map((json) => Shipment.fromJson(json)).toList());
  }

  Future<Shipment?> updateShipmentStatus(String id, String status) async {
    try {
      await _supabase.from('shipments').update({'status': status}).eq('id', id);
      return await getShipmentById(id);
    } catch (e) {
      print('Update shipment status error: $e');
      return null;
    }
  }

  Future<List<Shipment>> filterShipmentsByStatus(String status) async {
    try {
      final response = await _supabase.from('shipments').select('*').eq('status', status);
      return (response as List).map((json) => Shipment.fromJson(json)).toList();
    } catch (e) {
      print('Filter shipments by status error: $e');
      return [];
    }
  }
}
