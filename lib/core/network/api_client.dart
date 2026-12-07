import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';

class ApiClient {
  ApiClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  // Fix: sin timeout una petición colgada bloqueaba el flush (y el banner de
  // "Sincronizando"). El POST admite más tiempo porque envía imágenes base64.
  static const _getTimeout = Duration(seconds: 30);
  static const _postTimeout = Duration(seconds: 60);

  Uri resolve(String path, {Map<String, String>? queryParameters}) {
    return Uri.parse(
      '${AppEnv.hostApp}$path',
    ).replace(queryParameters: queryParameters);
  }

  static String requireToken(AuthSessionStore sessionStore) {
    final token = sessionStore.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
    }
    return token;
  }

  static void ensureAuthorized(http.Response response) {
    if (response.statusCode == 401) {
      throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
    }
  }

  Future<http.Response> get(Uri uri, {String? token}) {
    return _client
        .get(uri, headers: _headers(token: token))
        .timeout(_getTimeout);
  }

  Future<http.Response> post(Uri uri, {String? token, Object? body}) {
    return _client
        .post(
          uri,
          headers: _headers(token: token, hasBody: body != null),
          body: body != null ? jsonEncode(body) : null,
        )
        .timeout(_postTimeout);
  }

  Map<String, String> _headers({String? token, bool hasBody = false}) => {
    if (hasBody) 'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<T> send<T>({
    required Future<http.Response> Function() request,
    required T Function(http.Response response) onResponse,
    required String logTag,
    required String logMessage,
  }) async {
    try {
      final response = await request();
      return onResponse(response);
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.instance.error(
        logMessage,
        error: e,
        stackTrace: st,
        tag: logTag,
      );
      throw NetworkException(
        'No fue posible conectar con el servidor',
        cause: e,
      );
    }
  }
}
