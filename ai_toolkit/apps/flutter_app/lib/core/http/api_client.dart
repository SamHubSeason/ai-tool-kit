// HTTP client for API calls.
import 'package:dio/dio.dart';

import '../config/app_config.dart';
import '../errors/app_exceptions.dart';
import '../logging/app_logger.dart';

class ApiClient {
  late final Dio _dio;
  final AppLogger _logger = AppLogger();

  ApiClient({String? baseUrl, String? authToken}) {
    _dio = Dio(
      BaseOptions(
        baseUrl: baseUrl ?? AppConfig.apiUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
          if (authToken != null) 'Authorization': 'Bearer $authToken',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          _logger.debug('Request: ${options.method} ${options.path}');
          handler.next(options);
        },
        onResponse: (response, handler) {
          _logger.debug('Response: ${response.statusCode} ${response.requestOptions.path}');
          handler.next(response);
        },
        onError: (error, handler) {
          _logger.error('Error: ${error.message}');
          handler.next(error);
        },
      ),
    );
  }

  void setAuthToken(String? token) {
    if (token != null) {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    } else {
      _dio.options.headers.remove('Authorization');
    }
  }

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    dynamic data,
    Map<String, dynamic>? queryParameters,
    Options? options,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  AppException _handleError(DioException error) {
    if (error.response != null) {
      final statusCode = error.response!.statusCode;
      final data = error.response!.data;

      if (statusCode == 401) {
        return AuthenticationException(
          data['error']?['message'] ?? 'Authentication failed',
          code: data['error']?['code'],
        );
      } else if (statusCode == 404) {
        return NotFoundException(
          data['error']?['message'] ?? 'Resource not found',
          code: data['error']?['code'],
        );
      } else if (statusCode == 400) {
        return ValidationException(
          data['error']?['message'] ?? 'Validation failed',
          code: data['error']?['code'],
          details: data['error']?['details'],
        );
      } else {
        return NetworkException(
          data['error']?['message'] ?? 'Network error',
          code: data['error']?['code'],
        );
      }
    } else if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout) {
      return NetworkException('Verbindings-timeout. Controleer of de API server draait op ${AppConfig.apiBaseUrl}');
    } else if (error.type == DioExceptionType.connectionError) {
      // Connection refused of andere connection errors
      final errorMessage = error.message?.toLowerCase() ?? '';
      if (errorMessage.contains('connection refused') || 
          errorMessage.contains('failed host lookup') ||
          errorMessage.contains('network is unreachable')) {
        return NetworkException(
          'Kan niet verbinden met de API server. Zorg ervoor dat de server draait op ${AppConfig.apiBaseUrl}',
        );
      }
      return NetworkException(
        'Verbindingsfout: ${error.message ?? 'Onbekende fout'}. Controleer of de API server draait op ${AppConfig.apiBaseUrl}',
      );
    } else {
      // Check if error message contains connection refused
      final errorMessage = error.message?.toLowerCase() ?? '';
      if (errorMessage.contains('connection refused')) {
        return NetworkException(
          'Verbinding geweigerd. Zorg ervoor dat de API server draait op ${AppConfig.apiBaseUrl}',
        );
      }
      return NetworkException(error.message ?? 'Onbekende fout');
    }
  }
}

