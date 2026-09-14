import 'dart:convert';

import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/data/obras/mappers/remision_mapper.dart';
import 'package:skala/domain/entities/remision.dart';

/// Fix: listado real GET /api/v1/remisiones?consecutivo_obra=; mapeo en RemisionMapper.
class RemisionesRemoteDatasource {
  RemisionesRemoteDatasource({
    required AuthSessionStore sessionStore,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _apiClient = apiClient ?? ApiClient();

  final AuthSessionStore _sessionStore;
  final ApiClient _apiClient;

  Future<List<Remision>> fetchRemisiones({
    required String consecutivoObra,
  }) async {
    final token = ApiClient.requireToken(_sessionStore);

    final codigo = consecutivoObra.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Contrato sin consecutivo');
    }

    final uri = _apiClient.resolve(
      '/api/v1/remisiones',
      queryParameters: {'consecutivo_obra': codigo},
    );

    return _apiClient.send(
      request: () => _apiClient.get(uri, token: token),
      logTag: 'Remisiones',
      logMessage: 'Error de red cargando remisiones',
      onResponse: (response) {
        ApiClient.ensureAuthorized(response);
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
      },
    );
  }
}
