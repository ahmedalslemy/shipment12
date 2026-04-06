import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as gotrue;
import '../services/supabase_service.dart';
import '../models/user.dart';

/// Authentication service that handles both Supabase Auth and custom users table.
/// 
/// This service bridges the gap between:
/// - Supabase Auth (for session management and email confirmation)
/// - Custom users table (for role-based access control and additional user data)
class AuthService {
  // Use getter for lazy initialization - SupabaseService.client might not be ready at construction time
  gotrue.SupabaseClient get _supabase => SupabaseService.client;
  User? _currentUser;

  /// Current authenticated user.
  User? get currentUser => _currentUser;

  /// Sign in with email link (for admin users created via Supabase Auth).
  /// This sends a password reset email which the user clicks to complete registration.
  Future<void> signInWithEmailLink(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(
        email,
        redirectTo: '', // Empty redirect for web apps
      );
      print('Password reset email sent to $email');
    } catch (e) {
      print('Send password reset email error: $e');
      if (e.toString().contains('AuthApiError')) {
        throw Exception('Email not found. Please register first.');
      }
      throw Exception('Failed to send password reset email: $e');
    }
  }

  /// Sign up a new user. This creates the user in BOTH Supabase Auth and the custom users table.
  Future<User?> signUp({
    required String email,
    required String password,
    required String name,
    String? phone,
    String? role,
  }) async {
    try {
      print('Starting sign up process for email: $email, role: $role');
      // Step 1: Create user in Supabase Auth (with email confirmation)
      final authResponse = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {
          'name': name,
          if (phone != null) 'phone': phone,
          if (role != null) 'role': role,
        },
      );

      print('Supabase Auth sign up response: user=${authResponse.user}, session=${authResponse.session}');
      
      if (authResponse.user == null) {
        print('Sign up failed: No user returned from Supabase Auth');
        return null;
      }

      final gotrueUser = authResponse.user as gotrue.User;
      print('Supabase Auth user created: id=${gotrueUser.id}, email=${gotrueUser.email}');

      // Step 2: Create user in custom users table with plain password
      try {
        print('Creating custom user in database for: $email');
        await SupabaseService.client.from('users').insert({
          'email': gotrueUser.email,
          'password': password,
          'name': name,
          if (phone != null) 'phone': phone,
          if (role != null) 'role': role,
        });
        print('Custom user created for $email');
      } catch (e) {
        print('Failed to create custom user: $e');
        // Don't fail the entire sign-up if custom user creation fails
      }

      // Step 3: Update auth.users metadata with role from custom users table
      try {
        final customUserResponse = await SupabaseService.client
            .from('users')
            .select()
            .eq('email', gotrueUser.email!)
            .maybeSingle();

        print('Custom user lookup result: $customUserResponse');
        
        if (customUserResponse != null && customUserResponse['role'] != null) {
          await _supabase.auth.updateUser(
            gotrue.UserAttributes(
              data: {'role': customUserResponse['role'] as String},
            ),
          );
          print('Updated auth.users metadata with role: ${customUserResponse['role']}');
        }
      } catch (e) {
        print('Failed to update auth.users metadata: $e');
      }

      // Step 4: Create local user object
      _currentUser = User.fromSupabaseUser(gotrueUser);
      print('Local user object created: ${_currentUser?.toString()}');
      
      return _currentUser;
    } catch (e) {
      print('Sign up error: $e');
      return null;
    }
  }

  /// Sign in with email and password.
  /// This tries Supabase Auth first, then falls back to custom users table.
  Future<User?> signIn({
    required String email,
    required String password,
  }) async {
    // Step 1: Try Supabase Auth first (for email-confirmed users)
    try {
      final authResponse = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (authResponse.user != null) {
        final gotrueUser = authResponse.user as gotrue.User;
        
        // Step 2: Get role from custom users table or auth.users metadata
        try {
          final customUserResponse = await SupabaseService.client
              .from('users')
              .select()
              .eq('email', gotrueUser.email!)
              .maybeSingle();

          if (customUserResponse != null) {
            // Use role from custom users table if available
            final role = customUserResponse['role'] as String? ??
                         gotrueUser.userMetadata?['role'] as String? ??
                         'customer';
            
            // Create local user with role info
            _currentUser = User(
              id: gotrueUser.id,
              email: (gotrueUser.email ?? '') as String,
              name: customUserResponse['name'] as String? ??
                     gotrueUser.userMetadata?['name'] as String? ??
                     '',
              role: role,
              phone: customUserResponse['phone'] as String?,
            );

            print('Signed in successfully with Supabase Auth. Role: $role');
            return _currentUser;
          }
        } catch (e) {
          print('Failed to get user info from custom users table: $e');
        }

        // If no custom user, use auth.users metadata
        final role = gotrueUser.userMetadata?['role'] as String? ?? 'customer';
        _currentUser = User(
          id: gotrueUser.id,
          email: (gotrueUser.email ?? '') as String,
          name: gotrueUser.userMetadata?['name'] as String? ?? '',
          role: role,
          phone: null,
        );

        print('Signed in successfully with Supabase Auth. Role: $role');
        return _currentUser;
      }
    } catch (e) {
      // Supabase Auth failed - continue to custom users table fallback
      print('Supabase Auth failed, trying custom users table: $e');
    }

    // Step 3: If Supabase Auth fails, try custom users table (plain text password)
    try {
      print('Trying custom users table authentication for: $email');
      final authResult = await SupabaseService.client.rpc('authenticate_user', params: {
        'p_email': email,
        'p_password': password,
      });
      
      print('authenticate_user RPC result type: ${authResult.runtimeType}, value: $authResult');

      // Handle both list and dictionary response formats
      Map<String, dynamic>? userData;
      if (authResult is List && authResult.isNotEmpty) {
        userData = authResult.first as Map<String, dynamic>?;
      } else if (authResult is Map) {
        userData = authResult as Map<String, dynamic>;
      } else if (authResult is List && authResult.isEmpty) {
        print('No user found with email: $email');
        _errorMessage = 'Invalid email or password';
        return null;
      }

      if (userData != null) {
        final successValue = userData['success'];
        final isSuccess = successValue == true || successValue == 'true' || successValue == '1' || successValue == 1;
        
        if (isSuccess) {
          final userRole = userData['role'] as String? ?? 'customer';
          final userId = (userData['user_id'] as String?) ?? '';
          
          // Create a session in Supabase auth so RLS policies work
          // Use a anonymous sign-in to establish auth context
          await _createAnonSession(userId);
          
          _currentUser = User(
            id: userId,
            email: email,
            name: userData['name'] as String? ?? '',
            role: userRole,
            phone: userData['phone'] as String?,
          );

          print('Signed in successfully with custom users table. Role: $userRole');
          return _currentUser;
        } else {
          _errorMessage = 'Invalid email or password';
          return null;
        }
      }
    } catch (e) {
      print('Failed to authenticate with custom users table: $e');
      _errorMessage = 'Authentication error: $e';
    }

    // Authentication failed
    _errorMessage = 'Invalid email or password';
    return null;
  }

  /// Create an anonymous session to establish auth context for RLS
  Future<void> _createAnonSession(String userId) async {
    try {
      // Sign in anonymously to establish auth context
      // This allows RLS policies that check auth.uid() to work
      await SupabaseService.client.auth.signInWithPassword(
        email: 'anon@shipment.app',
        password: 'anon_password_placeholder',
      );
      debugPrint('Created anon session for RLS policies');
    } catch (e) {
      // If anon sign-in fails, try to set a guest session
      try {
        await SupabaseService.client.auth.updateUser(
          gotrue.UserAttributes(
            data: {
              'session_established': true,
              'custom_user_id': userId,
            },
          ),
        );
        debugPrint('Created guest session context for RLS policies');
      } catch (e2) {
        debugPrint('Failed to create session context: $e2');
      }
    }
  }

  /// Sign out current user.
  Future<void> signOut() async {
    try {
      await _supabase.auth.signOut();
      _currentUser = null;
      print('User signed out');
    } catch (e) {
      print('Sign out error: $e');
    }
  }

  /// Get current user from Supabase Auth session.
  Future<User?> getCurrentUser() async {
    try {
      final gotrueUser = await _supabase.auth.currentUser;
      
      if (gotrueUser != null) {
        // Get role from custom users table or auth.users metadata
        try {
          final customUserResponse = await SupabaseService.client
              .from('users')
              .select()
              .eq('email', gotrueUser.email!)
              .maybeSingle();

          if (customUserResponse != null) {
            final role = customUserResponse['role'] as String? ?? 
                         gotrueUser.userMetadata?['role'] as String? ??
                         'customer';
            
            _currentUser = User(
              id: gotrueUser.id,
              email: (gotrueUser.email ?? '') as String,
              name: customUserResponse['name'] as String? ??
                     gotrueUser.userMetadata?['name'] as String? ??
                     '',
              role: role,
              phone: customUserResponse['phone'] as String?,
            );

            print('Current user loaded. Role: $role');
            return _currentUser;
          }
        } catch (e) {
          print('Failed to get user info from custom users table: $e');
        }

        // Fallback to auth.users metadata
        final role = gotrueUser.userMetadata?['role'] as String? ?? 'customer';
        _currentUser = User(
          id: gotrueUser.id,
          email: (gotrueUser.email ?? '') as String,
          name: gotrueUser.userMetadata?['name'] as String? ?? '',
          role: role,
          phone: null,
        );

        print('Current user loaded from auth.users. Role: $role');
        return _currentUser;
      } else {
        _currentUser = null;
        return null;
      }
    } catch (e) {
      print('Get current user error: $e');
      _currentUser = null;
      return null;
    }
  }

  /// Update user profile.
  Future<void> updateProfile({
    String? name,
    String? phone,
  }) async {
    if (_currentUser != null) {
      try {
        await _supabase.auth.updateUser(
          gotrue.UserAttributes(
            data: {
              if (name != null) 'name': name,
              if (phone != null) 'phone': phone,
            },
          ),
        );

        // Also update custom users table
        try {
          await SupabaseService.client.from('users').update({
            if (name != null) 'name': name,
            if (phone != null) 'phone': phone,
          }).eq('email', _currentUser!.email);
          print('Updated custom users table');
        } catch (e) {
          print('Failed to update custom users table: $e');
        }

        // Update local user object
        _currentUser = User(
          id: _currentUser!.id,
          email: _currentUser!.email,
          name: name ?? _currentUser!.name,
          role: _currentUser!.role,
          phone: phone ?? _currentUser!.phone,
        );

        print('Profile updated');
      } catch (e) {
        print('Update profile error: $e');
      }
    }
  }

  /// Reset user password by sending email link.
  Future<void> resetPassword(String email) async {
    try {
      await _supabase.auth.resetPasswordForEmail(
        email,
        redirectTo: '', // Empty redirect for web apps
      );
      print('Password reset email sent to $email');
    } catch (e) {
      print('Reset password error: $e');
      if (e.toString().contains('AuthApiError')) {
        throw Exception('Email not found. Please register first.');
      }
      throw Exception('Failed to send password reset email: $e');
    }
  }

  /// Refresh current session.
  Future<bool> refreshSession() async {
    try {
      await _supabase.auth.refreshSession();
      
      // Reload current user
      final user = await getCurrentUser();
      return user != null;
    } catch (e) {
      print('Refresh session error: $e');
      return false;
    }
  }

  /// Error message for UI display.
  String? _errorMessage;
  String? get errorMessage => _errorMessage;
}
