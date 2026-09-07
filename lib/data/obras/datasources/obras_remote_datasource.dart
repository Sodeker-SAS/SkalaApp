import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/data/obras/mappers/contrato_obra_mapper.dart';
import 'package:skala/domian/entities/obra.dart';

class ObrasRemoteDatasource {
  ObrasRemoteDatasource({
    required AuthSessionStore sessionStore,
    http.Client? client,
  }) : _sessionStore = sessionStore,
       _client = client ?? http.Client();

  final AuthSessionStore _sessionStore;
  final http.Client _client;

  Future<List<Obra>> fetchObras() async {
    final token = _sessionStore.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
    }

    final uri = Uri.parse('${AppEnv.hostApp}/api/v1/contratos');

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
          'No se pudieron cargar los contratos (${response.statusCode})',
        );
      }

      final decoded = jsonDecode(response.body);
      if (decoded is! Map<String, dynamic>) {
        throw const NetworkException('Respuesta de contratos inválida');
      }

      final data = decoded['data'];
      if (data is! List) {
        throw const NetworkException('Respuesta de contratos sin data');
      }
      if (data.isNotEmpty) {
        AppLogger.instance.info(
          'Primer contrato raw: ${data.first}',
          tag: 'Obras',
        );
      }

      return ContratoObraMapper.fromJsonList(data);
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error de red cargando contratos',
        error: e,
        stackTrace: st,
        tag: 'Obras',
      );
      throw NetworkException(
        'No fue posible conectar con el servidor',
        cause: e,
      );
    }
  }
}
