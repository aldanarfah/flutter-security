// lib/core/constants/app_constants.dart

class AppConstants {
  AppConstants._();

  // ── API Configuration ──────────────────────────────────────────────────────
  // Menggunakan localhost karena Anda menjalankan Flutter di Chrome dan Spring di laptop yang sama.
  static const String baseUrl = 'http://localhost:8080';
  
  // Jika Spring Boot Anda menggunakan prefix /api (seperti pada log: /api/auth/login), 
  // pastikan Base URL atau pemanggilan di service sudah menyertakannya.
  static const int connectTimeout = 15000; // ms
  static const int receiveTimeout = 15000; // ms

  // ── Storage Keys ───────────────────────────────────────────────────────────
  static const String accessTokenKey  = 'access_token';
  static const String refreshTokenKey = 'refresh_token';
  static const String userDataKey     = 'user_data';

  // ── Token Config ───────────────────────────────────────────────────────────
  // Buffer waktu sebelum token expire untuk auto-refresh (dalam detik)
  static const int tokenRefreshBuffer = 60;

  // ── Routes ─────────────────────────────────────────────────────────────────
  static const String routeSplash   = '/';
  static const String routeLogin    = '/login';
  static const String routeRegister = '/register';
  static const String routeHome     = '/home';
  static const String routeProfile  = '/profile';
  static const String routeAdmin    = '/admin';

  // ── Roles ──────────────────────────────────────────────────────────────────
  static const String roleUser      = 'ROLE_USER';
  static const String roleModerator = 'ROLE_MODERATOR';
  static const String roleAdmin     = 'ROLE_ADMIN';
}