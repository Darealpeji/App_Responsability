import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../core/config.dart';

class ApiException implements Exception {
  final int status;
  final String message;

  ApiException(this.status, this.message);

  @override
  String toString() => 'ApiException($status): $message';
}

class ApiClient {
  final FlutterSecureStorage storage;
  late final Dio dio;
  bool _refreshing = false;

  ApiClient(this.storage) {
    dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 120),
        receiveTimeout: const Duration(seconds: 120),
        headers: {'content-type': 'application/json'},
      ),
    );
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storage.read(key: 'accessToken');
          if (token != null) {
            options.headers['authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          final is401 = error.response?.statusCode == 401;
          final alreadyRetried = error.requestOptions.extra['retried'] == true;
          if (is401 && !alreadyRetried && !error.requestOptions.path.startsWith('/api/auth/')) {
            final ok = await _refresh();
            if (ok) {
              final req = error.requestOptions;
              req.extra['retried'] = true;
              final token = await storage.read(key: 'accessToken');
              req.headers['authorization'] = 'Bearer $token';
              try {
                final response = await dio.fetch(req);
                return handler.resolve(response);
              } catch (e) {
                return handler.next(e as DioException);
              }
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  Future<bool> _refresh() async {
    if (_refreshing) return false;
    _refreshing = true;
    try {
      final refreshToken = await storage.read(key: 'refreshToken');
      if (refreshToken == null) return false;
      final response = await dio.post(
        '/api/auth/refresh',
        data: {'refreshToken': refreshToken},
        options: Options(headers: {'authorization': ''}),
      );
      await _saveTokens(response.data['accessToken'], response.data['refreshToken']);
      return true;
    } catch (_) {
      return false;
    } finally {
      _refreshing = false;
    }
  }

  Future<void> _saveTokens(String accessToken, String refreshToken) async {
    await storage.write(key: 'accessToken', value: accessToken);
    await storage.write(key: 'refreshToken', value: refreshToken);
  }

  Future<void> saveSession(String accessToken, String refreshToken) => _saveTokens(accessToken, refreshToken);

  Future<void> clearSession() async {
    await storage.delete(key: 'accessToken');
    await storage.delete(key: 'refreshToken');
  }

  Future<bool> hasSession() async => (await storage.read(key: 'accessToken')) != null;

  Never _throw(DioException e) {
    // ignore: avoid_print
    print('API ERROR type=${e.type} message=${e.message} error=${e.error}');
    final data = e.response?.data;
    final message = data is Map && data['message'] is String
        ? data['message'] as String
        : (e.response == null ? 'Erreur réseau (hors ligne)' : 'Erreur serveur (${e.response?.statusCode})');
    throw ApiException(e.response?.statusCode ?? 0, message);
  }

  Future<Map<String, dynamic>> get(String path) async {
    try {
      final r = await dio.get(path);
      return r.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _throw(e);
    }
  }

  Future<Map<String, dynamic>> post(String path, [Map<String, dynamic>? body]) async {
    try {
      final r = await dio.post(path, data: body);
      return r.data is Map<String, dynamic> ? r.data as Map<String, dynamic> : <String, dynamic>{};
    } on DioException catch (e) {
      _throw(e);
    }
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    try {
      final r = await dio.put(path, data: body);
      return r.data as Map<String, dynamic>;
    } on DioException catch (e) {
      _throw(e);
    }
  }
}
