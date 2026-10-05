import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/data/noconformidades/mappers/novedad_instalacion_mapper.dart';
import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';

// Fix: listado de no conformidades por remisión y sus adjuntos.
class NovedadInstalacionRemoteDatasource {
  NovedadInstalacionRemoteDatasource({
    required AuthorizedRequest authorized,
    ApiClient? apiClient,
  }) : _authorized = authorized,
       _apiClient = apiClient ?? ApiClient();

  // Fix: cada petición renueva el token si venció y reintenta una vez ante
  // 401 (AuthorizedRequest); antes iba con el token tal cual estuviera.
  final AuthorizedRequest _authorized;
  final ApiClient _apiClient;

  static const int rateLimitedStatus = 429;

  // Fix: filtro por codigo_remision (una petición por remisión, no por OP).
  Future<List<NovedadInstalacion>> fetchByRemision(String remisionCode) async {
    final uri = _apiClient.resolve(
      '/api/v1/novedades/instalacion',
      queryParameters: {'codigo_remision': remisionCode},
    );
    return _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.get(uri, token: token),
        logTag: 'Noconformidad',
        logMessage: 'Error de red cargando no conformidades',
        onResponse: (response) => _readData(
          response,
          'no conformidades',
        ).map(NovedadInstalacionMapper.fromJson).toList(),
      ),
    );
  }

  Future<List<SeguimientoAdjunto>> fetchAttachments(int novedadCode) async {
    final uri = _apiClient.resolve(
      '/api/v1/novedades/instalacion/adjuntos',
      queryParameters: {'codigo_novedad': '$novedadCode'},
    );
    return _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.get(uri, token: token),
        logTag: 'Noconformidad',
        logMessage: 'Error de red cargando adjuntos de no conformidad',
        onResponse: (response) => _readData(response, 'adjuntos')
            .map(NovedadInstalacionMapper.attachmentFromJson)
            .where((adjunto) => adjunto.url.isNotEmpty)
            .toList(),
      ),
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
