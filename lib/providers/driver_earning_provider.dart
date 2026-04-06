// lib/providers/driver_earning_provider.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/driver_earning.dart';

class DriverEarningProvider with ChangeNotifier {
  final SupabaseClient _supabase;
  
  List<DriverEarning> _earnings = [];
  bool _isLoading = false;
  String? _lastError;
  
  List<DriverEarning> get earnings => _earnings;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;
  
  double get totalPending => _earnings
      .where((e) => e.status == 'pending')
      .fold(0, (sum, e) => sum + e.totalAmount);
  
  double get totalPaid => _earnings
      .where((e) => e.status == 'paid')
      .fold(0, (sum, e) => sum + e.totalAmount);
  
  double get totalEarnings => _earnings
      .fold(0, (sum, e) => sum + e.totalAmount);
  
  DriverEarningProvider(this._supabase);
  
  Future<void> init() async {
    await loadEarnings();
  }
  
  Future<void> loadEarnings() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('driver_earnings')
          .select()
          .order('created_at', ascending: false);
      
      _earnings = response.map((e) => DriverEarning.fromMap(e)).toList();
      _lastError = null;
    } catch (e) {
      debugPrint('DriverEarningProvider error: $e');
      _lastError = e.toString();
      _earnings = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> loadEarningsForDriver(String driverId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('driver_earnings')
          .select()
          .eq('driver_id', driverId)
          .order('created_at', ascending: false);
      
      _earnings = response.map((e) => DriverEarning.fromMap(e)).toList();
    } catch (e) {
      debugPrint('DriverEarningProvider error: $e');
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> approveEarning(String earningId) async {
    try {
      await _supabase
          .from('driver_earnings')
          .update({'status': 'approved'})
          .eq('id', earningId);
      
      await loadEarnings();
    } catch (e) {
      debugPrint('Error approving earning: $e');
    }
  }
  
  Future<void> markAsPaid(String earningId) async {
    try {
      await _supabase
          .from('driver_earnings')
          .update({
            'status': 'paid',
            'payment_date': DateTime.now().toIso8601String(),
          })
          .eq('id', earningId);
      
      await loadEarnings();
    } catch (e) {
      debugPrint('Error marking earning as paid: $e');
    }
  }
}