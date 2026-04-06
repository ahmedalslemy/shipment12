// lib/providers/notification_provider.dart

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/notification.dart';

class NotificationProvider with ChangeNotifier {
  final SupabaseClient _supabase;
  
  List<AppNotification> _notifications = [];
  bool _isLoading = false;
  String? _lastError;
  int _unreadCount = 0;
  
  List<AppNotification> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;
  int get unreadCount => _unreadCount;
  
  NotificationProvider(this._supabase);
  
  Future<void> init() async {
    await loadNotifications();
  }
  
  Future<void> loadNotifications() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('notifications')
          .select()
          .order('created_at', ascending: false)
          .limit(100);
      
      _notifications = response.map((e) => AppNotification.fromMap(e)).toList();
      _unreadCount = _notifications.where((n) => !n.isRead).length;
      _lastError = null;
    } catch (e) {
      debugPrint('NotificationProvider error: $e');
      _lastError = e.toString();
      _notifications = [];
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> loadNotificationsForUser(String userId) async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final response = await _supabase
          .from('notifications')
          .select()
          .eq('user_id', userId)
          .order('created_at', ascending: false);
      
      _notifications = response.map((e) => AppNotification.fromMap(e)).toList();
      _unreadCount = _notifications.where((n) => !n.isRead).length;
    } catch (e) {
      debugPrint('NotificationProvider error: $e');
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> markAsRead(String notificationId) async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('id', notificationId);
      
      final index = _notifications.indexWhere((n) => n.id == notificationId);
      if (index != -1) {
        final oldNotif = _notifications[index];
        _notifications[index] = AppNotification(
          id: oldNotif.id,
          userId: oldNotif.userId,
          title: oldNotif.title,
          message: oldNotif.message,
          type: oldNotif.type,
          isRead: true,
          createdAt: oldNotif.createdAt,
        );
        _unreadCount = _notifications.where((n) => !n.isRead).length;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error marking notification as read: $e');
    }
  }
  
  Future<void> markAllAsRead() async {
    try {
      await _supabase
          .from('notifications')
          .update({'is_read': true})
          .eq('is_read', false);
      
      _notifications = _notifications.map((n) => AppNotification(
        id: n.id,
        userId: n.userId,
        title: n.title,
        message: n.message,
        type: n.type,
        isRead: true,
        createdAt: n.createdAt,
      )).toList();
      _unreadCount = 0;
      notifyListeners();
    } catch (e) {
      debugPrint('Error marking all notifications as read: $e');
    }
  }
  
  Future<void> addNotification({
    required String userId,
    required String title,
    required String message,
    String type = 'info',
  }) async {
    try {
      await _supabase.from('notifications').insert({
        'user_id': userId,
        'title': title,
        'message': message,
        'type': type,
        'is_read': false,
      });
      await loadNotifications();
    } catch (e) {
      debugPrint('Error adding notification: $e');
    }
  }
}