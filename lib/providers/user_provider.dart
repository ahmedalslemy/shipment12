import 'dart:async';
import 'package:flutter/material.dart';
import '../models/user.dart';
import '../services/user_service.dart';

/// Manages user data state with service integration.
/// 
/// This provider integrates with UserService for:
/// - Real-time data synchronization via Supabase channels
/// - CRUD operations delegation to service layer
/// - Proper error handling and loading states
class UserProvider with ChangeNotifier {
  final UserService _userService;
  
  List<User> _users = [];
  bool _isLoading = false;
  String? _lastError;
  
  // Real-time stream subscription
  StreamSubscription<List<User>>? _streamSubscription;

  /// Exposed state properties
  List<User> get users => _users;
  bool get isLoading => _isLoading;
  String? get lastError => _lastError;

  /// Constructor with service dependency injection
  UserProvider(this._userService);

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
      final users = await _userService.getAllUsers();
      _users = users;
    } catch (e) {
      // Log error but don't crash - UI can show empty state
      debugPrint('UserProvider initialization error: $e');
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Subscribe to real-time user updates from Supabase
  Future<void> subscribeToRealtime() async {
    try {
      _streamSubscription?.cancel();
      _streamSubscription = _userService.getUsersStream().listen(
        (users) {
          _users = users;
          notifyListeners();
        },
        onError: (error) {
          debugPrint('UserProvider realtime subscription error: $error');
        },
        onDone: () {
          debugPrint('UserProvider realtime stream closed');
        },
      );
    } catch (e) {
      debugPrint('Failed to subscribe to user realtime updates: $e');
    }
  }

  /// Fetch all users from service
  Future<void> fetchAllUsers() async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    
    try {
      final users = await _userService.getAllUsers();
      _users = users;
    } catch (e) {
      debugPrint('Failed to fetch users: $e');
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Fetch users by role from service
  Future<void> fetchUsersByRole(String role) async {
    _isLoading = true;
    _lastError = null;
    notifyListeners();
    
    try {
      final users = await _userService.getUsersByRole(role);
      _users = users;
    } catch (e) {
      debugPrint('Failed to fetch users by role: $e');
      _lastError = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Update user role via service layer
  Future<void> updateUserRole(String userId, String role) async {
    try {
      final user = _users.firstWhere((u) => u.id == userId);
      final updatedUser = User(
        id: user.id,
        email: user.email,
        role: role,
        name: user.name,
        phone: user.phone,
        createdAt: user.createdAt,
      );
      
      await _userService.updateUser(userId, updatedUser);
      // Refresh list after update
      await fetchAllUsers();
    } catch (e) {
      debugPrint('Failed to update user role: $e');
      _lastError = e.toString();
      rethrow; // Let caller handle the error
    }
  }

  /// Delete a user via service layer
  Future<void> deleteUser(String id) async {
    try {
      await _userService.deleteUser(id);
      // Refresh list after deletion
      await fetchAllUsers();
    } catch (e) {
      debugPrint('Failed to delete user: $e');
      _lastError = e.toString();
      rethrow; // Let caller handle the error
    }
  }

  /// Create a new user
  Future<bool> createUser(Map<String, dynamic> userData) async {
    try {
      await _userService.createUser(userData);
      // Refresh list after creation
      await fetchAllUsers();
      return true;
    } catch (e) {
      debugPrint('Failed to create user: $e');
      _lastError = e.toString();
      return false;
    }
  }

  /// Update an existing user
  Future<bool> updateUser(String id, Map<String, dynamic> userData) async {
    try {
      // Get existing user first
      final existingUser = await _userService.getUserById(id);
      if (existingUser == null) return false;

      // Build updated user object
      final updatedUser = User(
        id: id,
        email: userData['email'] as String? ?? existingUser.email,
        role: userData['role'] as String? ?? existingUser.role,
        name: userData['name'] as String? ?? existingUser.name,
        phone: userData['phone'] as String? ?? existingUser.phone,
        createdAt: existingUser.createdAt,
      );

      await _userService.updateUser(id, updatedUser);
      // Refresh list after update
      await fetchAllUsers();
      return true;
    } catch (e) {
      debugPrint('Failed to update user: $e');
      _lastError = e.toString();
      return false;
    }
  }

  /// Load users (alias for fetchAllUsers)
  Future<void> loadUsers() async {
    await fetchAllUsers();
  }

  /// Get user by ID from local state
  User? getUser(String id) {
    try {
      return _users.firstWhere((u) => u.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get user by ID from service (useful for fresh data)
  Future<User?> getUserFromService(String id) async {
    try {
      return await _userService.getUserById(id);
    } catch (e) {
      debugPrint('Failed to get user from service: $e');
      return null;
    }
  }

  /// Get users by role from local state
  List<User> getByRole(String role) {
    return _users.where((u) => u.role == role).toList();
  }

  /// Initialize on first use (alternative to initState for ChangeNotifier)
  Future<void> init() async {
    await _initializeData();
    await subscribeToRealtime();
  }
}
