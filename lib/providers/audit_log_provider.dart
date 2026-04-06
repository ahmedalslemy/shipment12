// lib/providers/audit_log_provider.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/audit_log.dart';

class AuditLogProvider with ChangeNotifier {
  final SupabaseClient _supabase;
  
  List<AuditLog> _auditLogs = [];
  bool _isLoading = false;
  String? _lastError;
  
  List<AuditLog> get auditLogs => _auditLogs;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;
  
  AuditLogProvider(this._supabase);
  
  Future<void> init() async {
    await loadAuditLogs();
  }
  
  Future<void> loadAuditLogs({int limit = 50}) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('audit_logs')
          .select()
          .order('created_at', ascending: false)
          .limit(limit);
      
      _auditLogs = response.map((e) => AuditLog.fromMap(e)).toList();
      _lastError = null;
    } catch (e) {
      debugPrint('AuditLogProvider error: $e');
      _lastError = e.toString();
      _auditLogs = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> loadAuditLogsForUser(String userId, {int limit = 50}) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('audit_logs')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false)
          .limit(limit);
      
      _auditLogs = response.map((e) => AuditLog.fromMap(e)).toList();
    } catch (e) {
      debugPrint('AuditLogProvider error: $e');
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> loadAuditLogsByEntity(String entityType, String entityId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('audit_logs')
          .select()
          .eq('entity_type', entityType)
          .eq('entity_id', entityId)
          .order('created_at', ascending: false);
      
      _auditLogs = response.map((e) => AuditLog.fromMap(e)).toList();
    } catch (e) {
      debugPrint('AuditLogProvider error: $e');
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> addAuditLog({
    String? userId,
    required String action,
    required String entityType,
    String? entityId,
    Map<String, dynamic>? details,
  }) async {
    try {
      await _supabase.from('audit_logs').insert({
        if (userId != null) 'user_id': userId,
        'action': action,
        'entity_type': entityType,
        if (entityId != null) 'entity_id': entityId,
        if (details != null) 'details': details,
      });
      await loadAuditLogs();
    } catch (e) {
      debugPrint('Error adding audit log: $e');
    }
  }
}