import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/data/piezas/mappers/pieza_obra_mapper.dart';
import 'package:skala/domain/entities/pieza_obra.dart';

/// Fix: GET /api/v1/piezas?codigo_obra=&codigo_remision=&orden_produccion=&pieza=;
/// mapeo en PiezaObraMapper.
class PiezasRemoteDatasource {
  PiezasRemoteDatasource({
    required AuthorizedRequest authorized,
    ApiClient? apiClient,
  }) : _authorized = authorized,
       _apiClient = apiClient ?? ApiClient();

  // Fix: cada petición renueva el token si venció y reintenta una vez ante
  // 401 (AuthorizedRequest); antes iba con el token tal cual estuviera.
  final AuthorizedRequest _authorized;
  final ApiClient _apiClient;

  Future<List<PiezaObra>> fetchPieces({
    String? obraCode,
    String? remissionCode,
    String? productionOrder,
    int? piece,
  }) async {
    final queryParameters = <String, String>{
      if (obraCode != null && obraCode.trim().isNotEmpty)
        'codigo_obra': obraCode.trim(),
      if (remissionCode != null && remissionCode.trim().isNotEmpty)
        'codigo_remision': remissionCode.trim(),
      if (productionOrder != null && productionOrder.trim().isNotEmpty)
        'orden_produccion': productionOrder.trim(),
      if (piece != null) 'pieza': piece.toString(),
    };
    if (queryParameters.isEmpty) {
      throw const ValidationException('Falta el código de obra o remisión');
    }

    final uri = _apiClient.resolve(
      '/api/v1/piezas',
      queryParameters: queryParameters,
    );

    return _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.get(uri, token: token),
        logTag: 'Piezas',
        logMessage: 'Error de red cargando piezas',
        onResponse: (response) {
          ApiClient.ensureAuthorized(response);
          if (response.statusCode < 200 || response.statusCode >= 300) {
            throw NetworkException(
              'No se pudieron cargar las piezas (${response.statusCode})',
            );
          }

          final decoded = jsonDecode(response.body);
          if (decoded is! Map<String, dynamic>) {
            throw const NetworkException('Respuesta de piezas inválida');
          }

          final data = decoded['data'];
          if (data is! List) {
            throw const NetworkException('Respuesta de piezas sin data');
          }

          return PiezaObraMapper.fromJsonList(data);
        },
      ),
    );
  }
}
