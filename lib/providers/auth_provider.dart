// lib/providers/auth_provider.dart
import 'package:flutter/material.dart';
import '../core/network/api_client.dart';
import '../core/network/api_exception.dart';
import '../core/utils/secure_storage.dart';
import '../data/models/auth_model.dart';
import '../data/services/auth_service.dart';

/// Status autentikasi aplikasi.
enum AuthStatus {
  initial,       // Baru dibuka, belum cek sesi
  authenticated, // Login berhasil / sesi aktif
  unauthenticated, // Tidak ada sesi / logout
  loading,       // Proses login/register/logout
}

/// Provider utama untuk state autentikasi.
/// Digunakan oleh seluruh aplikasi via Provider.of / Consumer.
class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final SecureStorageService _storage;

  AuthProvider({
    AuthService? authService,
    SecureStorageService? storage,
  })  : _authService = authService ?? AuthService.instance,
        _storage = storage ?? SecureStorageService.instance {
    // Hubungkan callback 401 ke fungsi logout
    ApiClient.instance.onUnauthorized = _forceLogout;
    // Cek sesi yang tersimpan saat provider dibuat
    _checkExistingSession();
  }

  // ── State ──────────────────────────────────────────────────────────────────
  AuthStatus _status = AuthStatus.initial;
  AuthResponse? _currentUser;
  UserProfile? _userProfile;
  String? _errorMessage;

  // ── Getters ────────────────────────────────────────────────────────────────
  AuthStatus get status        => _status;
  AuthResponse? get currentUser => _currentUser;
  UserProfile? get userProfile  => _userProfile;
  String? get errorMessage      => _errorMessage;

  bool get isAuthenticated => _status == AuthStatus.authenticated;
  bool get isLoading       => _status == AuthStatus.loading;
  bool get isAdmin         => _currentUser?.isAdmin ?? false;
  bool get isModerator     => _currentUser?.isModerator ?? false;
  String get username      => _currentUser?.username ?? '';
  String get role          => _currentUser?.role ?? '';

  // ── CHECK EXISTING SESSION ──────────────────────────────────────────────────
  Future<void> _checkExistingSession() async {
    final hasSession = await _storage.hasActiveSession();
    if (hasSession) {
      try {
        // Ambil data user yang tersimpan, lalu validasi dengan hit profile
        _status = AuthStatus.loading;
        notifyListeners();

        final profile = await _authService.getProfile();
        _userProfile = profile;
        _status = AuthStatus.authenticated;
      } catch (e) {
        // Token invalid / expired dan refresh juga gagal
        await _storage.clearAll();
        _status = AuthStatus.unauthenticated;
      }
    } else {
      _status = AuthStatus.unauthenticated;
    }
    notifyListeners();
  }

  // ── LOGIN ──────────────────────────────────────────────────────────────────
  Future<bool> login({required String username, required String password}) async {
    _setLoading();

    try {
      final response = await _authService.login(
        LoginRequest(username: username, password: password),
      );
      _currentUser = response;
      _userProfile = await _authService.getProfile();
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  // ── REGISTER ────────────────────────────────────────────────────────────────
  Future<bool> register({
    required String username,
    required String email,
    required String password,
    required String fullName,
  }) async {
    _setLoading();

    try {
      final response = await _authService.register(
        RegisterRequest(
          username: username,
          email: email,
          password: password,
          fullName: fullName,
        ),
      );
      _currentUser = response;
      _userProfile = await _authService.getProfile();
      _status = AuthStatus.authenticated;
      _errorMessage = null;
      notifyListeners();
      return true;
    } on ApiException catch (e) {
      _errorMessage = e.message;
      _status = AuthStatus.unauthenticated;
      notifyListeners();
      return false;
    }
  }

  // ── LOGOUT ──────────────────────────────────────────────────────────────────
  Future<void> logout() async {
    _setLoading();
    await _authService.logout();
    _clearSession();
  }

  // ── REFRESH PROFILE ─────────────────────────────────────────────────────────
  Future<void> refreshProfile() async {
    try {
      _userProfile = await _authService.getProfile();
      notifyListeners();
    } catch (_) {}
  }

  // ── FORCE LOGOUT (dipanggil dari ApiClient saat 401 tidak bisa di-recover) ──
  void _forceLogout() {
    _clearSession();
  }

  // ── CLEAR ERROR ────────────────────────────────────────────────────────────
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // ── PRIVATE HELPERS ────────────────────────────────────────────────────────
  void _setLoading() {
    _status = AuthStatus.loading;
    _errorMessage = null;
    notifyListeners();
  }

  void _clearSession() {
    _currentUser = null;
    _userProfile = null;
    _status = AuthStatus.unauthenticated;
    _errorMessage = null;
    notifyListeners();
  }
}
