import 'package:dio/dio.dart';
import 'package:logger/logger.dart';
import '../../config/app_config.dart';
import 'storage_service.dart';

class ApiService {
  static late Dio _dio;
  static final Logger _logger = Logger();
  
  static Future<void> init() async {
    _dio = Dio(BaseOptions(
      baseUrl: AppConfig.currentBaseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));
    
    // Add interceptors
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        final token = await StorageService.getSecure('auth_token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        _logger.i('Request: ${options.method} ${options.path}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        _logger.i('Response: ${response.statusCode}');
        return handler.next(response);
      },
      onError: (DioException error, handler) {
        _logger.e('Error: ${error.message}');
        return handler.next(error);
      },
    ));
  }
  
  static Dio get dio => _dio;
  
  static Future<Map<String, dynamic>> get(String endpoint) async {
    try {
      final response = await _dio.get(endpoint);
      return response.data;
    } on DioException catch (e) {
      return _handleError(e);
    }
  }
  
  static Future<Map<String, dynamic>> post(
    String endpoint,
    Map<String, dynamic>? data,
  ) async {
    try {
      final response = await _dio.post(endpoint, data: data);
      return response.data;
    } on DioException catch (e) {
      return _handleError(e);
    }
  }
  
  static Future<Map<String, dynamic>> put(
    String endpoint,
    Map<String, dynamic>? data,
  ) async {
    try {
      final response = await _dio.put(endpoint, data: data);
      return response.data;
    } on DioException catch (e) {
      return _handleError(e);
    }
  }
  
  static Future<Map<String, dynamic>> delete(String endpoint) async {
    try {
      final response = await _dio.delete(endpoint);
      return response.data;
    } on DioException catch (e) {
      return _handleError(e);
    }
  }
  
  static Map<String, dynamic> _handleError(DioException error) {
    if (error.response != null) {
      final data = error.response!.data;
      final message = data['message'] ?? 'Server error';
      return {'success': false, 'message': message};
    } else if (error.type == DioExceptionType.connectionTimeout) {
      return {'success': false, 'message': 'Connection timeout'};
    } else if (error.type == DioExceptionType.connectionError) {
      return {'success': false, 'message': 'No internet connection'};
    } else {
      return {'success': false, 'message': error.message ?? 'Unknown error'};
    }
  }
}