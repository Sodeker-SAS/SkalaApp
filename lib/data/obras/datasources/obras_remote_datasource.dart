import 'dart:convert';

import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/data/obras/mappers/contrato_obra_mapper.dart';
import 'package:skala/domain/entities/obra.dart';

class ObrasRemoteDatasource {
  ObrasRemoteDatasource({
    required AuthSessionStore sessionStore,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _apiClient = apiClient ?? ApiClient();

  final AuthSessionStore _sessionStore;
  final ApiClient _apiClient;

  Future<List<Obra>> fetchObras() async {
    final token = ApiClient.requireToken(_sessionStore);
    final uri = _apiClient.resolve('/api/v1/contratos');

    return _apiClient.send(
      request: () => _apiClient.get(uri, token: token),
      logTag: 'Obras',
      logMessage: 'Error de red cargando contratos',
      onResponse: (response) {
        ApiClient.ensureAuthorized(response);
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
      },
    );
  }
}
