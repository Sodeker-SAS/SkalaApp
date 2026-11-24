import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/data/obras/mappers/remision_detalle_mapper.dart';

/// Fix: detalle real GET /api/v1/remision/{consecutivo}; un fetch sirve GENERAL + DETALLES.
class RemisionDetalleRemoteDatasource {
  RemisionDetalleRemoteDatasource({
    required AuthorizedRequest authorized,
    ApiClient? apiClient,
  }) : _authorized = authorized,
       _apiClient = apiClient ?? ApiClient();

  // Fix: cada petición renueva el token si venció y reintenta una vez ante
  // 401 (AuthorizedRequest); antes iba con el token tal cual estuviera.
  final AuthorizedRequest _authorized;
  final ApiClient _apiClient;

  Future<RemisionDetalleMapped> fetchDetalle({
    required String consecutivo,
  }) async {
    final codigo = consecutivo.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Remisión sin consecutivo');
    }

    final uri = _apiClient.resolve('/api/v1/remision/$codigo');

    return _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.get(uri, token: token),
        logTag: 'RemisionDetalle',
        logMessage: 'Error de red cargando detalle de remisión',
        onResponse: (response) {
          ApiClient.ensureAuthorized(response);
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

          return RemisionDetalleMapper.fromData(
            Map<String, dynamic>.from(data),
          );
        },
      ),
    );
  }
}
