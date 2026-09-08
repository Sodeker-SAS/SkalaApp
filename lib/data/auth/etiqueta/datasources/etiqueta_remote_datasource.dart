import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/data/auth/etiqueta/mappers/etiqueta_mapper.dart';
import 'package:skala/domian/entities/etiqueta.dart';

/// Fix: GET /api/v1/etiqueta/{codigo} para el escáner de piezas.
class EtiquetaRemoteDatasource {
  EtiquetaRemoteDatasource({
    required AuthSessionStore sessionStore,
    http.Client? client,
  })  : _sessionStore = sessionStore,
        _client = client ?? http.Client();

  final AuthSessionStore _sessionStore;
  final http.Client _client;

  Future<Etiqueta> fetchByCode(String code) async {
    final token = _sessionStore.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
    }

    final codigo = code.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Código de etiqueta vacío');
    }

    final encoded = Uri.encodeComponent(codigo);
    final uri = Uri.parse('${AppEnv.hostApp}/api/v1/etiqueta/$encoded');

    try {
      final response = await _client.get(
        uri,
        headers: {
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 401) {
        throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
      }
      if (response.statusCode == 404) {
        throw const ValidationException('Etiqueta no encontrada');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw NetworkException(
          'No se pudo consultar la etiqueta (${response.statusCode})',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const NetworkException('Respuesta de etiqueta inválida');
      }

      final data = decoded['data'];
      if (data is! Map) {
        throw const NetworkException('Respuesta de etiqueta sin data');
      }

      return EtiquetaMapper.fromData(Map<String, dynamic>.from(data));
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error de red consultando etiqueta',
        error: e,
        stackTrace: st,
        tag: 'Etiqueta',
      );
      throw NetworkException(
        'No fue posible conectar con el servidor',
        cause: e,
      );
    }
  }
}
