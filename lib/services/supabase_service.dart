// lib/services/supabase_service.dart

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient? _client;
  static SupabaseClient? _adminClient;

  static Future<void> initialize({
    required String url,
    required String anonKey,
  }) async {
    await Supabase.initialize(
      url: url,
      anonKey: anonKey,
    );
    _client = Supabase.instance.client;
    
    // Create admin client with service role key to bypass RLS
    // This is for local development only - in production use edge functions
    _adminClient = SupabaseClient(
      url,
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU',
    );
  }

  static SupabaseClient get client {
    if (_client == null) {
      throw Exception('SupabaseService not initialized. Call SupabaseService.initialize() first.');
    }
    return _client!;
  }

  /// Admin client that bypasses RLS - use for admin screens
  static SupabaseClient get adminClient {
    if (_adminClient == null) {
      debugPrint('WARNING: adminClient is null, reinitializing...');
      // Try to reinitialize
      _adminClient = SupabaseClient(
        'http://localhost:54321',
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZS1kZW1vIiwicm9sZSI6InNlcnZpY2Vfcm9sZSIsImV4cCI6MTk4MzgxMjk5Nn0.EGIM96RAZx35lJzdJsyH-qQwv8Hdp7fsn3W0YpN81IU',
      );
    }
    return _adminClient!;
  }

  /// Helper to check if user is authenticated
  static bool get isAuthenticated {
    try {
      return client.auth.currentUser != null;
    } catch (e) {
      return false;
    }
  }

  /// Get current user ID
  static String? get currentUserId {
    try {
      return client.auth.currentUser?.id;
    } catch (e) {
      return null;
    }
  }
}
