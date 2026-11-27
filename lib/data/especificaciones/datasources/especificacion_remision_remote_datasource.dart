import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/data/especificaciones/datasources/especificacion_remision_datasource.dart';
import 'package:skala/data/especificaciones/mappers/especificacion_remision_mapper.dart';
import 'package:skala/domain/entities/especificacion_remision.dart';

// Ruta real del EndPoint
const _specificationsPath = '';

class EspecificacionRemisionRemoteDatasource
    implements EspecificacionRemisionDatasource {
  EspecificacionRemisionRemoteDatasource({
    required AuthorizedRequest authorized,
    ApiClient? apiClient,
  }) : _authorized = authorized,
       _apiClient = apiClient ?? ApiClient();

  final AuthorizedRequest _authorized;
  final ApiClient _apiClient;

  @override
  Future<List<EspecificacionRemision>> fetchSpecifications({
    String? obraCode,
    String? remissionCode,
  }) async {
    final queryParameters = <String, String>{
      if (obraCode != null && obraCode.trim().isNotEmpty)
        'codigo_obra': obraCode.trim(),
      if (remissionCode != null && remissionCode.trim().isNotEmpty)
        'codigo_remision': remissionCode.trim(),
    };
    if (queryParameters.isEmpty) {
      throw const ValidationException('Falta el código de obra o remisión');
    }

    final uri = _apiClient.resolve(
      _specificationsPath,
      queryParameters: queryParameters,
    );
    return _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.get(uri, token: token),
        logTag: 'Especificaciones',
        logMessage: 'Error de red cargando especificaciones',
        onResponse: (response) {
          ApiClient.ensureAuthorized(response);
          if (response.statusCode < 200 || response.statusCode >= 300) {
            throw NetworkException(
              'No se pudo Cargar la especificación (${response.statusCode})',
            );
          }

          final decoded = jsonDecode(response.body);
          if (decoded is! Map<String, dynamic>) {
            throw const NetworkException(
              'Respuiesta de especificación inválida',
            );
          }

          final data = decoded['data'];
          if (data is! List) {
            throw const NetworkException(
              'Respuesta de especificación sin data',
            );
          }

          return EspecificacionRemisionMapper.fromJsonList(data);
        },
      ),
    );
  }
}
