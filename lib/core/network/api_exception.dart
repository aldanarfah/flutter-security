// lib/core/network/api_exception.dart
import 'package:dio/dio.dart';

/// Representasi error API yang terstruktur.
/// Mengkonversi DioException menjadi pesan yang ramah pengguna.
class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? errorCode;

  const ApiException({
    required this.message,
    this.statusCode,
    this.errorCode,
  });

  factory ApiException.fromDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const ApiException(
          message: 'Koneksi timeout. Periksa koneksi internet Anda.',
          errorCode: 'TIMEOUT',
        );

      case DioExceptionType.connectionError:
        return const ApiException(
          message: 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
          errorCode: 'CONNECTION_ERROR',
        );

      case DioExceptionType.badResponse:
        return _handleBadResponse(e.response);

      default:
        return ApiException(
          message: e.message ?? 'Terjadi kesalahan. Coba lagi.',
          errorCode: 'UNKNOWN',
        );
    }
  }

  static ApiException _handleBadResponse(Response? response) {
    if (response == null) {
      return const ApiException(message: 'Tidak ada respons dari server.');
    }

    final data = response.data;
    String message = 'Terjadi kesalahan.';
    String? errorCode;

    // Parsing response error dari Spring Boot GlobalExceptionHandler
    if (data is Map<String, dynamic>) {
      message = data['message'] ?? message;
      errorCode = data['error'];
    }

    return ApiException(
      message: message,
      statusCode: response.statusCode,
      errorCode: errorCode,
    );
  }

  bool get isUnauthorized => statusCode == 401;
  bool get isForbidden    => statusCode == 403;
  bool get isNotFound     => statusCode == 404;
  bool get isConflict     => statusCode == 409;
  bool get isLocked       => statusCode == 423;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
