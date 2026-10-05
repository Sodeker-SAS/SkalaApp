import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/data/seguimiento/mappers/seguimiento_obra_mapper.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';

// Fix: listado de seguimientos por obra y sus adjuntos (GET).
class SeguimientoObraRemoteDatasource {
  SeguimientoObraRemoteDatasource({
    required AuthorizedRequest authorized,
    ApiClient? apiClient,
  }) : _authorized = authorized,
       _apiClient = apiClient ?? ApiClient();

  // Fix: cada petición renueva el token si venció y reintenta una vez ante
  // 401 (AuthorizedRequest); antes iba con el token tal cual estuviera.
  final AuthorizedRequest _authorized;
  final ApiClient _apiClient;

  Future<List<SeguimientoObra>> fetchByProject(String projectCode) {
    return _fetchList({
      'codigo_obra': projectCode,
      'origen': 'obra',
    }, 'Error de red cargando seguimientos de la obra');
  }

  // Fix: seguimientos de una remisión (?codigo_remision=).
  Future<List<SeguimientoObra>> fetchByRemision(String remisionCode) {
    return _fetchList({
      'codigo_remision': remisionCode,
    }, 'Error de red cargando seguimientos de la remisión');
  }

  // Fix: obra y remisión usan el mismo endpoint; solo cambia el filtro.
  Future<List<SeguimientoObra>> _fetchList(
    Map<String, String> queryParameters,
    String logMessage,
  ) async {
    final uri = _apiClient.resolve(
      '/api/v1/seguimientos/instalacion',
      queryParameters: queryParameters,
    );

    return _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.get(uri, token: token),
        logTag: 'Seguimiento',
        logMessage: logMessage,
        onResponse: (response) => _readData(
          response,
          'seguimientos',
        ).map(SeguimientoObraMapper.fromJson).toList(),
      ),
    );
  }

  Future<List<SeguimientoAdjunto>> fetchAttachments(int trackingCode) async {
    final uri = _apiClient.resolve(
      '/api/v1/seguimientos/instalacion/adjuntos',
      queryParameters: {'codigo_seguimiento': '$trackingCode'},
    );

    return _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.get(uri, token: token),
        logTag: 'Seguimiento',
        logMessage: 'Error de red cargando adjuntos de seguimiento',
        onResponse: (response) => _readData(response, 'adjuntos')
            .map(SeguimientoObraMapper.attachmentFromJson)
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
