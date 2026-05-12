// lib/core/network/api_client.dart
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import '../constants/app_constants.dart';
import '../utils/secure_storage.dart';

/// Dio HTTP Client dengan JWT Interceptor.
///
/// Fitur:
/// 1. Otomatis menyisipkan Authorization header pada setiap request
/// 2. Auto-refresh access token saat expired (sebelum request dikirim)
/// 3. Retry request setelah token diperbarui
/// 4. Handle 401 → logout otomatis jika refresh token juga gagal
/// 5. Timeout dan error handling standar
class ApiClient {
  ApiClient._();
  static final ApiClient _instance = ApiClient._();
  static ApiClient get instance => _instance;

  late final Dio _dio;
  bool _isInitialized = false;

  // Callback untuk paksa logout dari luar (dihubungkan ke AuthProvider)
  Function()? onUnauthorized;

  void initialize() {
    if (_isInitialized) return;

    _dio = Dio(BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(milliseconds: AppConstants.connectTimeout),
      receiveTimeout: const Duration(milliseconds: AppConstants.receiveTimeout),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    _dio.interceptors.add(_JwtInterceptor(
      dio: _dio,
      storage: SecureStorageService.instance,
      onUnauthorized: () => onUnauthorized?.call(),
    ));

    // Logging interceptor (aktifkan saat development)
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      error: true,
      logPrint: (obj) => debugPrint(obj.toString()),
    ));

    _isInitialized = true;
  }

  Dio get dio {
    if (!_isInitialized) initialize();
    return _dio;
  }
}

// ============================================================
// JWT INTERCEPTOR
// ============================================================

class _JwtInterceptor extends Interceptor {
  final Dio dio;
  final SecureStorageService storage;
  final Function()? onUnauthorized;
  bool _isRefreshing = false;

  // Daftar path yang tidak perlu token
  static const _publicPaths = [
    '/api/auth/login',
    '/api/auth/register',
    '/api/auth/refresh',
    '/api/public',
    '/actuator/health',
  ];

  _JwtInterceptor({
    required this.dio,
    required this.storage,
    this.onUnauthorized,
  });

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    // Skip token untuk endpoint publik
    if (_isPublicPath(options.path)) {
      return handler.next(options);
    }

    final accessToken = await storage.getAccessToken();

    if (accessToken == null) {
      return handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.unknown,
          message: 'No access token found',
        ),
      );
    }

    // Cek apakah token akan segera expired (buffer 60 detik)
    try {
      final expiryDate = JwtDecoder.getExpirationDate(accessToken);
      final bufferTime = DateTime.now().add(
        const Duration(seconds: AppConstants.tokenRefreshBuffer),
      );

      if (expiryDate.isBefore(bufferTime)) {
        // Token akan expired — coba refresh sebelum kirim request
        await _refreshToken();
        final newToken = await storage.getAccessToken();
        options.headers['Authorization'] = 'Bearer $newToken';
        return handler.next(options);
      }
    } catch (_) {
      // Token tidak bisa di-decode — lanjut saja, biar server yang tolak
    }

    options.headers['Authorization'] = 'Bearer $accessToken';
    return handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (err.response?.statusCode == 401 && !_isPublicPath(err.requestOptions.path)) {
      // Access token rejected — coba refresh
      try {
        await _refreshToken();
        final newToken = await storage.getAccessToken();

        // Retry request asli dengan token baru
        final retryOptions = err.requestOptions;
        retryOptions.headers['Authorization'] = 'Bearer $newToken';

        final response = await dio.fetch(retryOptions);
        return handler.resolve(response);
      } catch (_) {
        // Refresh juga gagal → paksa logout
        await storage.clearAll();
        onUnauthorized?.call();
        return handler.reject(err);
      }
    }

    return handler.next(err);
  }

  Future<void> _refreshToken() async {
    if (_isRefreshing) return;
    _isRefreshing = true;

    try {
      final refreshToken = await storage.getRefreshToken();
      if (refreshToken == null) throw Exception('No refresh token');

      // Gunakan Dio baru (tanpa interceptor) untuk refresh
      final refreshDio = Dio(BaseOptions(
        baseUrl: AppConstants.baseUrl,
        headers: {'Content-Type': 'application/json'},
      ));

      final response = await refreshDio.post(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final data = response.data['data'];
      await storage.saveAccessToken(data['accessToken']);
      await storage.saveRefreshToken(data['refreshToken']);
    } finally {
      _isRefreshing = false;
    }
  }

  bool _isPublicPath(String path) =>
      _publicPaths.any((p) => path.startsWith(p));
}

// Fallback debug print
void debugPrint(String message) {
  // ignore: avoid_print
  print('[ApiClient] $message');
}
