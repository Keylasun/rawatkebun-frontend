import 'dart:async';
import 'package:dio/dio.dart';
import '../config/app_config.dart';
import 'auth_manager.dart';

class ApiException implements Exception {
  ApiException({
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  @override
  String toString() => message;
}

class ApiService {
  ApiService({
    required this._authManager,
    void Function()? onUnauthorized,
  }) {
    _onUnauthorized = onUnauthorized;
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.defaultBaseUrl,
        connectTimeout: AppConfig.connectTimeout,
        receiveTimeout: AppConfig.receiveTimeout,
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          options.baseUrl = await _authManager.getEffectiveBaseUrl();
          final path = options.path;
          final isPublicAuth =
              path.contains('/api/auth/login') ||
              path.contains('/api/auth/register') ||
              path.contains('/health') ||
              path.contains('/api/recommendations/catalog');

          if (!isPublicAuth) {
            final token = await _authManager.getToken();
            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
            }
          }
          handler.next(options);
        },
        onError: (error, handler) {
          final status = error.response?.statusCode;
          final path = error.requestOptions.path;
          final isAuthEndpoint =
              path.contains('/api/auth/login') ||
              path.contains('/api/auth/register');
          if (status == 401 && !isAuthEndpoint) {
            _onUnauthorized?.call();
          }
          handler.next(error);
        },
      ),
    );
  }

  final AuthManager _authManager;
  void Function()? _onUnauthorized;
  late final Dio _dio;

  void setUnauthorizedHandler(void Function() handler) {
    _onUnauthorized = handler;
  }

  Dio get client => _dio;

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final resp = await _dio.get<Map<String, dynamic>>(
        path,
        queryParameters: queryParameters,
      );
      return resp.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw mapDioError(e, isLoginEndpoint: false);
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    bool isLoginEndpoint = false,
  }) async {
    try {
      final resp = await _dio.post<Map<String, dynamic>>(path, data: data);
      return resp.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw mapDioError(e, isLoginEndpoint: isLoginEndpoint);
    }
  }

  Future<Map<String, dynamic>> put(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final resp = await _dio.put<Map<String, dynamic>>(path, data: data);
      return resp.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw mapDioError(e, isLoginEndpoint: false);
    }
  }

  Future<Map<String, dynamic>> patch(
    String path, {
    Map<String, dynamic>? data,
  }) async {
    try {
      final resp = await _dio.patch<Map<String, dynamic>>(path, data: data);
      return resp.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw mapDioError(e, isLoginEndpoint: false);
    }
  }

  Future<Map<String, dynamic>> delete(String path) async {
    try {
      final resp = await _dio.delete<Map<String, dynamic>>(path);
      return resp.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw mapDioError(e, isLoginEndpoint: false);
    }
  }

  ApiException mapDioError(
    DioException e, {
    required bool isLoginEndpoint,
  }) {
    if (e.type == DioExceptionType.connectionError) {
      return ApiException(
        message: 'Tidak ada koneksi internet atau server tidak dapat dijangkau. Periksa jaringan Anda lalu coba lagi.',
      );
    }
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return ApiException(
        message: 'Server tidak merespons. Coba beberapa saat lagi.',
      );
    }

    final status = e.response?.statusCode;
    final body = e.response?.data;
    String? serverMsg;
    final fieldErrors = <String, String>{};

    if (body is Map) {
      if (body['message'] is String) {
        serverMsg = body['message'] as String;
      }
      if (body['errors'] is Map) {
        (body['errors'] as Map).forEach((k, v) {
          fieldErrors[k.toString()] = v.toString();
        });
      }
    }

    if (status == 401) {
      if (isLoginEndpoint) {
        return ApiException(
          statusCode: 401,
          message: 'Username/email atau password salah.',
        );
      }
      return ApiException(
        statusCode: 401,
        message: 'Sesi Anda berakhir, silakan login kembali.',
      );
    }
    if (status == 400 || status == 409) {
      return ApiException(
        statusCode: status,
        message: serverMsg ?? 'Data yang dikirim tidak valid.',
        fieldErrors: fieldErrors,
      );
    }
    if (status == 404) {
      return ApiException(
        statusCode: 404,
        message: serverMsg ?? 'Data tidak ditemukan atau sudah dihapus.',
      );
    }
    if (status != null && status >= 500) {
      return ApiException(
        statusCode: status,
        message: 'Terjadi gangguan pada server. Coba lagi nanti.',
      );
    }

    return ApiException(
      statusCode: status,
      message: serverMsg ?? 'Permintaan gagal diproses. Coba lagi.',
      fieldErrors: fieldErrors,
    );
  }
}
