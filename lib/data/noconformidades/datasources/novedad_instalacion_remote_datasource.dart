import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/data/noconformidades/mappers/novedad_instalacion_mapper.dart';
import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';

// Fix: listado de no conformidades por orden de producción y sus adjuntos.
class NovedadInstalacionRemoteDatasource {
  NovedadInstalacionRemoteDatasource({
    required AuthSessionStore sessionStore,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _apiClient = apiClient ?? ApiClient();

  final AuthSessionStore _sessionStore;
  final ApiClient _apiClient;

  static const int rateLimitedStatus = 429;

  Future<List<NovedadInstalacion>> fetchByProductionOrder(
    String productionOrder,
  ) async {
    final token = ApiClient.requireToken(_sessionStore);
    final uri = _apiClient.resolve(
      '/api/v1/novedades/instalacion',
      queryParameters: {'orden_produccion': productionOrder},
    );
    return _apiClient.send(
      request: () => _apiClient.get(uri, token: token),
      logTag: 'Noconformidad',
      logMessage: 'Error de red cargando no conformidades',
      onResponse: (response) => _readData(
        response,
        'no conformidades',
      ).map(NovedadInstalacionMapper.fromJson).toList(),
    );
  }

  Future<List<SeguimientoAdjunto>> fetchAttachments(int novedadCode) async {
    final token = ApiClient.requireToken(_sessionStore);
    final uri = _apiClient.resolve(
      '/api/v1/novedades/instalacion/adjuntos',
      queryParameters: {'codigo_novedad': '$novedadCode'},
    );
    return _apiClient.send(
      request: () => _apiClient.get(uri, token: token),
      logTag: 'Noconformidad',
      logMessage: 'Error de red cargando adjuntos de no conformidad',
      onResponse: (response) => _readData(response, 'adjuntos')
          .map(NovedadInstalacionMapper.attachmentFromJson)
          .where((adjunto) => adjunto.url.isNotEmpty)
          .toList(),
    );
  }

  static List<Map<String, dynamic>> _readData(
    http.Response response,
    String label,
  ) {
    ApiClient.ensureAuthorized(response);
    // Fix: 429 = límite de peticiones del backend; `cause` lleva el código
    // para que el caso de uso deje de consultar (si no, bloquea toda la app).
    if (response.statusCode == rateLimitedStatus) {
      throw const NetworkException(
        'El servidor está ocupado. Intenta de nuevo en un momento.',
        cause: rateLimitedStatus,
      );
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NetworkException(
        'No se pudieron cargar los $label (${response.statusCode})',
      );
    }
    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
      throw NetworkException('Respuesta de $label inválida');
    }
    return (decoded['data'] as List)
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }
}
