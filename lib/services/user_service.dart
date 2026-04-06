// lib/services/user_service.dart

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/user.dart' as app;
import './supabase_service.dart';

class UserService {
  // Use admin client to bypass RLS for admin screens
  SupabaseClient get _supabase => SupabaseService.adminClient;

  Future<List<app.User>> getAllUsers() async {
    try {
      final currentUser = SupabaseService.client.auth.currentUser;
      debugPrint('UserService - Current user: ${currentUser?.email ?? 'none'}');
      
      final response = await _supabase
          .from('users')
          .select('id, email, role, name, phone, created_at');
      
      final users = (response as List).map((json) => app.User.fromJson(json)).toList();
      debugPrint('UserService - Got ${users.length} users');
      
      return users;
    } catch (e) {
      debugPrint('Get all users error: $e');
      rethrow;
    }
  }

  Future<List<app.User>> getUsers() async => getAllUsers();

  Future<app.User?> getUserById(String id) async {
    try {
      final response = await _supabase.from('users').select('*').eq('id', id).single();
      return app.User.fromJson(response);
    } catch (e) {
      print('Get user by ID error: $e');
      return null;
    }
  }

  Future<List<app.User>> getUsersByRole(String role) async {
    try {
      final response = await _supabase
          .from('users')
          .select('id, email, role, name, phone, created_at')
          .eq('role', role);
      return (response as List).map((json) => app.User.fromJson(json)).toList();
    } catch (e) {
      print('Get users by role error: $e');
      return [];
    }
  }

  Future<app.User?> updateUser(String id, app.User updatedUser) async {
    try {
      await _supabase.from('users').update({
        'email': updatedUser.email,
        'role': updatedUser.role,
        'name': updatedUser.name,
        'phone': updatedUser.phone,
      }).eq('id', id);
      return await getUserById(id);
    } catch (e) {
      print('Update user error: $e');
      return null;
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      await _supabase.from('users').delete().eq('id', id);
    } catch (e) {
      print('Delete user error: $e');
    }
  }

  Future<app.User?> createUser(Map<String, dynamic> userData) async {
    try {
      final response = await _supabase.from('users').insert(userData).select().single();
      return app.User.fromJson(response);
    } catch (e) {
      print('Create user error: $e');
      return null;
    }
  }

  // Real-time subscription for user updates
  Stream<List<app.User>> getUsersStream() {
    return _supabase
        .from('users')
        .stream(primaryKey: ['id'])
        .map((data) => data.map((json) => app.User.fromJson(json)).toList());
  }
}
