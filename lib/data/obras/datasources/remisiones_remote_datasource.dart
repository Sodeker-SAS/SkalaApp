import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/data/obras/mappers/remision_mapper.dart';
import 'package:skala/domian/entities/remision.dart';

/// Fix: listado real GET /api/v1/remisiones?consecutivo_obra=; mapeo en RemisionMapper.
class RemisionesRemoteDatasource {
  RemisionesRemoteDatasource({
    required AuthSessionStore sessionStore,
    http.Client? client,
  }) : _sessionStore = sessionStore,
       _client = client ?? http.Client();

  final AuthSessionStore _sessionStore;
  final http.Client _client;

  Future<List<Remision>> fetchRemisiones({
    required String consecutivoObra,
  }) async {
    final token = _sessionStore.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
    }

    final codigo = consecutivoObra.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Contrato sin consecutivo');
    }

    final uri = Uri.parse('${AppEnv.hostApp}/api/v1/remisiones').replace(
      queryParameters: {'consecutivo_obra': codigo},
    );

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
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw NetworkException(
          'No se pudieron cargar las remisiones (${response.statusCode})',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const NetworkException('Respuesta de remisiones inválida');
      }

      final data = decoded['data'];
      if (data is! List) {
        throw const NetworkException('Respuesta de remisiones sin data');
      }

      return RemisionMapper.fromJsonList(data);
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error de red cargando remisiones',
        error: e,
        stackTrace: st,
        tag: 'Remisiones',
      );
      throw NetworkException(
        'No fue posible conectar con el servidor',
        cause: e,
      );
    }
  }
}
