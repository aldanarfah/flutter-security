// lib/data/services/auth_service.dart
import 'package:dio/dio.dart';
import '../../core/network/api_client.dart';
import '../../core/network/api_exception.dart';
import '../../core/utils/secure_storage.dart';
import '../models/auth_model.dart';

/// Service untuk semua operasi autentikasi.
/// Berkomunikasi langsung dengan Spring Boot backend.
class AuthService {
  AuthService._();
  static final AuthService instance = AuthService._();

  Dio get _dio => ApiClient.instance.dio;
  final _storage = SecureStorageService.instance;

  // ── REGISTER ────────────────────────────────────────────────────────────────
  Future<AuthResponse> register(RegisterRequest request) async {
    try {
      final response = await _dio.post(
        '/api/auth/register',
        data: request.toJson(),
      );

      final authResponse = AuthResponse.fromJson(response.data['data']);
      await _saveTokens(authResponse);
      return authResponse;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ── LOGIN ────────────────────────────────────────────────────────────────────
  Future<AuthResponse> login(LoginRequest request) async {
    try {
      final response = await _dio.post(
        '/api/auth/login',
        data: request.toJson(),
      );

      final authResponse = AuthResponse.fromJson(response.data['data']);
      await _saveTokens(authResponse);
      return authResponse;
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ── LOGOUT ───────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    try {
      final refreshToken = await _storage.getRefreshToken();
      if (refreshToken != null) {
        await _dio.post(
          '/api/auth/logout',
          data: {'refreshToken': refreshToken},
        );
      }
    } catch (_) {
      // Tetap lanjut clear storage meski request gagal
    } finally {
      await _storage.clearAll();
    }
  }

  // ── GET PROFILE ──────────────────────────────────────────────────────────────
  Future<UserProfile> getProfile() async {
    try {
      final response = await _dio.get('/api/profile');
      return UserProfile.fromJson(response.data['data']);
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ── GET ALL USERS (Admin) ────────────────────────────────────────────────────
  Future<List<Map<String, dynamic>>> getAllUsers({int page = 0, int size = 10}) async {
    try {
      final response = await _dio.get(
        '/api/admin/users',
        queryParameters: {'page': page, 'size': size},
      );
      final content = response.data['data']['content'] as List;
      return content.cast<Map<String, dynamic>>();
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ── TOGGLE USER LOCK (Admin) ──────────────────────────────────────────────────
  Future<void> toggleUserLock(String userId) async {
    try {
      await _dio.patch('/api/admin/users/$userId/toggle-lock');
    } on DioException catch (e) {
      throw ApiException.fromDioException(e);
    }
  }

  // ── RESTORE SESSION ──────────────────────────────────────────────────────────
  /// Coba restore sesi dari storage (untuk auto-login saat app dibuka).
  Future<AuthResponse?> restoreSession() async {
    try {
      final userDataJson = await _storage.getUserData();
      final accessToken = await _storage.getAccessToken();
      final refreshToken = await _storage.getRefreshToken();

      if (userDataJson == null || accessToken == null || refreshToken == null) {
        return null;
      }

      // Data tersimpan tapi kita perlu refresh token untuk verifikasi
      // JwtDecoder akan cek expire di interceptor saat request pertama
      return null; // Akan di-handle oleh interceptor saat load profile
    } catch (_) {
      return null;
    }
  }

  // ── PRIVATE HELPERS ──────────────────────────────────────────────────────────
  Future<void> _saveTokens(AuthResponse response) async {
    await _storage.saveAccessToken(response.accessToken);
    await _storage.saveRefreshToken(response.refreshToken);
    await _storage.saveUserData(response.toJson());
  }
}
