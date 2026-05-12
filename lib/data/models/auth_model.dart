// lib/data/models/auth_model.dart
import 'dart:convert';
import 'package:equatable/equatable.dart';

// ============================================================
// REQUEST MODELS
// ============================================================

class LoginRequest {
  final String username;
  final String password;

  const LoginRequest({required this.username, required this.password});

  Map<String, dynamic> toJson() => {
    'username': username,
    'password': password,
  };
}

class RegisterRequest {
  final String username;
  final String email;
  final String password;
  final String fullName;

  const RegisterRequest({
    required this.username,
    required this.email,
    required this.password,
    required this.fullName,
  });

  Map<String, dynamic> toJson() => {
    'username': username,
    'email': email,
    'password': password,
    'fullName': fullName,
  };
}

// ============================================================
// RESPONSE MODELS
// ============================================================

class AuthResponse extends Equatable {
  final String accessToken;
  final String refreshToken;
  final String tokenType;
  final int expiresIn;
  final String username;
  final String email;
  final String role;

  const AuthResponse({
    required this.accessToken,
    required this.refreshToken,
    required this.tokenType,
    required this.expiresIn,
    required this.username,
    required this.email,
    required this.role,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) => AuthResponse(
    accessToken:  json['accessToken'] ?? '',
    refreshToken: json['refreshToken'] ?? '',
    tokenType:    json['tokenType'] ?? 'Bearer',
    expiresIn:    json['expiresIn'] ?? 900,
    username:     json['username'] ?? '',
    email:        json['email'] ?? '',
    role:         json['role'] ?? 'ROLE_USER',
  );

  String toJson() => jsonEncode({
    'username': username,
    'email': email,
    'role': role,
  });

  // Helper role checks
  bool get isAdmin     => role == 'ROLE_ADMIN';
  bool get isModerator => role == 'ROLE_MODERATOR' || isAdmin;
  bool get isUser      => true;

  String get roleDisplay {
    switch (role) {
      case 'ROLE_ADMIN':     return 'Administrator';
      case 'ROLE_MODERATOR': return 'Moderator';
      default:               return 'User';
    }
  }

  @override
  List<Object?> get props => [username, email, role];
}

// ============================================================
// USER PROFILE MODEL
// ============================================================

class UserProfile extends Equatable {
  final String username;
  final String email;
  final String fullName;
  final String role;
  final String lastLogin;

  const UserProfile({
    required this.username,
    required this.email,
    required this.fullName,
    required this.role,
    required this.lastLogin,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
    username:  json['username'] ?? '',
    email:     json['email'] ?? '',
    fullName:  json['fullName'] ?? '',
    role:      json['role'] ?? 'ROLE_USER',
    lastLogin: json['lastLogin'] ?? 'N/A',
  );

  String get roleDisplay {
    switch (role) {
      case 'ROLE_ADMIN':     return 'Administrator';
      case 'ROLE_MODERATOR': return 'Moderator';
      default:               return 'User';
    }
  }

  bool get isAdmin => role == 'ROLE_ADMIN';

  @override
  List<Object?> get props => [username, email, role];
}

// ============================================================
// API RESPONSE WRAPPER
// ============================================================

class ApiResponse<T> {
  final bool success;
  final String message;
  final T? data;

  const ApiResponse({
    required this.success,
    required this.message,
    this.data,
  });
}
