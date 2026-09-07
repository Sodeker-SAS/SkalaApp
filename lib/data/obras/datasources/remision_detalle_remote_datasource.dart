import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/data/obras/mappers/remision_detalle_mapper.dart';

/// Fix: detalle real GET /api/v1/remision/{consecutivo}; un fetch sirve GENERAL + DETALLES.
class RemisionDetalleRemoteDatasource {
  RemisionDetalleRemoteDatasource({
    required AuthSessionStore sessionStore,
    http.Client? client,
  }) : _sessionStore = sessionStore,
       _client = client ?? http.Client();

  final AuthSessionStore _sessionStore;
  final http.Client _client;

  Future<RemisionDetalleMapped> fetchDetalle({
    required String consecutivo,
  }) async {
    final token = _sessionStore.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
    }

    final codigo = consecutivo.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Remisión sin consecutivo');
    }

    final uri = Uri.parse('${AppEnv.hostApp}/api/v1/remision/$codigo');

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
        throw const ValidationException('Remisión no encontrada');
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw NetworkException(
          'No se pudo cargar el detalle de remisión (${response.statusCode})',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const NetworkException('Respuesta de detalle inválida');
      }

      final data = decoded['data'];
      if (data is! Map) {
        throw const NetworkException('Respuesta de detalle sin data');
      }

      return RemisionDetalleMapper.fromData(Map<String, dynamic>.from(data));
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error de red cargando detalle de remisión',
        error: e,
        stackTrace: st,
        tag: 'RemisionDetalle',
      );
      throw NetworkException(
        'No fue posible conectar con el servidor',
        cause: e,
      );
    }
  }
}