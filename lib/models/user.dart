// lib/models/user.dart

import 'package:supabase_flutter/supabase_flutter.dart' as gotrue;

class User {
  final String id;
  final String email;
  final String role; // 'admin', 'driver', 'staff', 'customer'
  final String? name;
  final String? phone;
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.email,
    required this.role,
    this.name,
    this.phone,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'email': email,
      'role': role,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (createdAt != null) 'created_at': createdAt?.toIso8601String(),
    };
  }

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] as String,
      email: map['email'] as String,
      role: map['role'] as String,
      name: map['name'] as String?,
      phone: map['phone'] as String?,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : null,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User.fromMap(json);
  }

  /// Factory constructor to create User from Supabase GoTrueUser
  factory User.fromSupabaseUser(gotrue.User supabaseUser) {
    return User(
      id: supabaseUser.id,
      email: supabaseUser.email ?? '',
      role: supabaseUser.userMetadata?['role'] ?? 'customer',
      name: supabaseUser.userMetadata?['name'],
      phone: supabaseUser.userMetadata?['phone'],
      createdAt: DateTime.parse(supabaseUser.createdAt),
    );
  }
}
