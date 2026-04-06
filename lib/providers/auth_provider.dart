import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as gotrue;
import '../models/user.dart' as app;
import '../services/auth_service.dart';
import '../services/supabase_service.dart';

/// Manages authentication state and user session.
class AuthProvider with ChangeNotifier {
  final AuthService _authService = AuthService();
  app.User? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  app.User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  AuthProvider() {
    // Use listen: false to prevent early context access in web builds
    // Only listen to auth state changes if client is available
    try {
      SupabaseService.client.auth.onAuthStateChange.listen((event) {
        final gotrueUser = event.session?.user;
        if (gotrueUser != null) {
          _currentUser = app.User.fromSupabaseUser(gotrueUser);
        }
        _isLoading = false;
        _errorMessage = null;
        notifyListeners();
      });
    } catch (e) {
      print('AuthProvider init - SupabaseService not ready: $e');
    }
  }

  /// Initialize auth state from cached session.
  Future<void> initialize() async {
    try {
      final gotrueUser = SupabaseService.client.auth.currentUser;
      if (gotrueUser != null) {
        _currentUser = app.User.fromSupabaseUser(gotrueUser);
      }
    } catch (e) {
      print('AuthProvider.initialize error: $e');
    }
    notifyListeners();
  }

  /// Sign in with email and password using custom users table.
  Future<bool> signIn(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    try {
      final user = await _authService.signIn(email: email, password: password);
      if (user != null) {
        _currentUser = user;
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Invalid email or password';
      }
    } catch (e) {
      _errorMessage = e.toString().contains('AuthApiError')
          ? 'Authentication failed. Please check your credentials.'
          : e.toString();
      print('AuthProvider.signIn error: $e');
    } finally {
      _isLoading = false;
    }
    return false;
  }

  /// Sign up with email and password using custom users table.
  Future<bool> signUp({
    required String email,
    required String password,
    required String name,
    required String role,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    try {
      print('AuthProvider.signUp called for email: $email, role: $role');
      final user = await _authService.signUp(
        email: email,
        password: password,
        name: name,
        phone: null, // Phone is optional in custom users table
      );
      
      print('AuthService.signUp returned: ${user != null ? 'User object' : 'null'}');
      
      if (user != null) {
        // Sync role to Supabase auth metadata
        try {
          await SupabaseService.client.auth.updateUser(
            gotrue.UserAttributes(data: {'role': role}),
          );
          print('Role synced to Supabase auth metadata');
        } catch (e) {
          print('Failed to sync role to Supabase auth: $e');
        }
        
        _currentUser = user;
        _isLoading = false;
        notifyListeners();
        print('AuthProvider.signUp completed successfully');
        return true;
      } else {
        _errorMessage = 'Sign-up failed. Email might already be registered.';
        print('Sign-up failed - user was null');
      }
    } catch (e) {
      _errorMessage = e.toString().contains('AuthApiError')
          ? 'Sign-up failed. Email might already be registered.'
          : e.toString();
      print('AuthProvider.signUp error: $e');
    } finally {
      _isLoading = false;
      print('AuthProvider.signUp finished, isLoading: $_isLoading');
    }
    return false;
  }

  /// Verify email after sign-up by sending password reset email.
  Future<bool> verifyEmail(String email) async {
    _isLoading = true;
    try {
      await _authService.resetPassword(email);
      print('AuthProvider.verifyEmail completed');
      return true;
    } catch (e) {
      print('AuthProvider.verifyEmail error: $e');
      return false;
    } finally {
      _isLoading = false;
    }
  }

  /// Sign out current user.
  Future<void> signOut() async {
    try {
      await _authService.signOut();
      _currentUser = null;
      notifyListeners();
    } catch (e) {
      print('AuthProvider.signOut error: $e');
    }
  }

  /// Reset user password by sending email link.
  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    try {
      await _authService.resetPassword(email);
      print('AuthProvider.resetPassword completed');
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      print('AuthProvider.resetPassword error: $e');
      return false;
    } finally {
      _isLoading = false;
    }
  }

  /// Refresh current session.
  Future<bool> refreshSession() async {
    try {
      await SupabaseService.client.auth.refreshSession();
      notifyListeners();
      return true;
    } catch (e) {
      print('AuthProvider.refreshSession error: $e');
      return false;
    }
  }
}
