// lib/core/utils/secure_storage.dart
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';

/// Wrapper untuk flutter_secure_storage.
/// - Android: menggunakan EncryptedSharedPreferences (AES-256 via Android Keystore)
/// - iOS: menggunakan Keychain Services
/// 
/// Token TIDAK pernah disimpan di SharedPreferences biasa atau localStorage.
class SecureStorageService {
  SecureStorageService._();
  static final SecureStorageService _instance = SecureStorageService._();
  static SecureStorageService get instance => _instance;

  final _storage = const FlutterSecureStorage(
    aOptions: AndroidOptions(
      encryptedSharedPreferences: true, // AES-256 encryption
    ),
    iOptions: IOSOptions(
      accessibility: KeychainAccessibility.first_unlock, // Accessible after first unlock
    ),
  );

  // ── Access Token ───────────────────────────────────────────────────────────

  Future<void> saveAccessToken(String token) =>
      _storage.write(key: AppConstants.accessTokenKey, value: token);

  Future<String?> getAccessToken() =>
      _storage.read(key: AppConstants.accessTokenKey);

  // ── Refresh Token ──────────────────────────────────────────────────────────

  Future<void> saveRefreshToken(String token) =>
      _storage.write(key: AppConstants.refreshTokenKey, value: token);

  Future<String?> getRefreshToken() =>
      _storage.read(key: AppConstants.refreshTokenKey);

  // ── User Data ──────────────────────────────────────────────────────────────

  Future<void> saveUserData(String json) =>
      _storage.write(key: AppConstants.userDataKey, value: json);

  Future<String?> getUserData() =>
      _storage.read(key: AppConstants.userDataKey);

  // ── Clear (Logout) ─────────────────────────────────────────────────────────

  /// Hapus semua data sesi saat logout.
  Future<void> clearAll() => _storage.deleteAll();

  /// Cek apakah ada sesi aktif.
  Future<bool> hasActiveSession() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }
}
