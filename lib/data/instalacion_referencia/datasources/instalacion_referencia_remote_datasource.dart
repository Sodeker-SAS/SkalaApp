import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/core/network/authorized_request.dart';

/// Endpoints de instalación por referencia. Devuelve el `data` del API tal
/// cual (listas/mapas JSON): el repositorio lo guarda en caché y lo mapea.
class InstalacionReferenciaRemoteDatasource {
  InstalacionReferenciaRemoteDatasource({
    required AuthorizedRequest authorized,
    ApiClient? apiClient,
  }) : _authorized = authorized,
       _apiClient = apiClient ?? ApiClient();

  static const _tag = 'InstalacionReferencia';

  /// Piezas por envío que acepta POST /piezas/instalacion.
  static const maxUnitsPerBatch = 100;

  final AuthorizedRequest _authorized;
  final ApiClient _apiClient;

  /// GET /api/v1/obras/{codigo_obra}/referencias
  Future<List<dynamic>> fetchReferences(String obraCode) {
    final code = obraCode.trim();
    if (code.isEmpty) {
      throw const ValidationException('Falta el código de obra');
    }
    final uri = _apiClient.resolve(
      '/api/v1/obras/${Uri.encodeComponent(code)}/referencias',
    );
    return _getList(uri, 'No se pudieron cargar las referencias');
  }

  /// GET /api/v1/piezas de la referencia (o «Sin referencia» con null). Trae
  /// todas las remitidas de la referencia; el filtro por estado es local para
  /// que una sola caché sirva a todas las pestañas.
  Future<List<dynamic>> fetchUnits({
    required String obraCode,
    required int? contractItemId,
  }) {
    final code = obraCode.trim();
    if (code.isEmpty) {
      throw const ValidationException('Falta el código de obra');
    }
    final uri = _apiClient.resolve(
      '/api/v1/piezas',
      queryParameters: {
        'codigo_obra': code,
        if (contractItemId != null)
          'id_item_contrato': contractItemId.toString()
        else
          'sin_referencia': '1',
      },
    );
    return _getList(uri, 'No se pudieron cargar las unidades');
  }

  /// POST /api/v1/piezas/instalacion. Todo o nada en el servidor.
  Future<void> installBatch({
    required List<Map<String, dynamic>> pieces,
    required List<String> steps,
  }) async {
    if (pieces.isEmpty || steps.isEmpty) {
      throw const ValidationException('Selecciona unidades y pasos');
    }
    if (pieces.length > maxUnitsPerBatch) {
      throw const ValidationException(
        'Máximo $maxUnitsPerBatch unidades por envío',
      );
    }
    final uri = _apiClient.resolve('/api/v1/piezas/instalacion');
    final body = <String, dynamic>{'piezas': pieces, 'pasos': steps};

    await _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.post(uri, token: token, body: body),
        logTag: _tag,
        logMessage: 'Error de red enviando instalación masiva',
        onResponse: (response) {
          ApiClient.ensureAuthorized(response);
          if (response.statusCode == 422) {
            AppLogger.instance.warning(
              'instalacion 422: ${jsonEncode(body)} → ${response.body}',
              tag: _tag,
            );
            throw ValidationException(validationMessage(response.body));
          }
          if (response.statusCode < 200 || response.statusCode >= 300) {
            throw NetworkException(
              'No se pudo enviar la instalación (${response.statusCode})',
            );
          }
        },
      ),
    );
  }

  Future<List<dynamic>> _getList(Uri uri, String errorMessage) {
    return _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.get(uri, token: token),
        logTag: _tag,
        logMessage: errorMessage,
        onResponse: (http.Response response) {
          ApiClient.ensureAuthorized(response);
          if (response.statusCode == 404) {
            throw ValidationException(_message(response.body) ?? errorMessage);
          }
          if (response.statusCode < 200 || response.statusCode >= 300) {
            throw NetworkException('$errorMessage (${response.statusCode})');
          }
          final decoded = jsonDecode(response.body);
          final data = decoded is Map<String, dynamic> ? decoded['data'] : null;
          if (data is! List) {
            throw NetworkException('$errorMessage: respuesta inválida');
          }
          return data;
        },
      ),
    );
  }

  /// La causa real de un 422 viene en `errors` (campo → mensajes).
  static String validationMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final errors = decoded['errors'];
        if (errors is Map) {
          final messages = errors.values
              .expand((value) => value is List ? value : [value])
              .map((value) => value.toString().trim())
              .where((value) => value.isNotEmpty)
              .toList();
          if (messages.isNotEmpty) return messages.join('\n');
        }
      }
    } on FormatException {
      // Cuerpo no JSON: mensaje genérico.
    }
    return _message(body) ?? 'La instalación fue rechazada';
  }

  static String? _message(String body) {
    try {
      final decoded = jsonDecode(body);
      final message = decoded is Map<String, dynamic>
          ? decoded['message']
          : null;
      return message is String && message.trim().isNotEmpty
          ? message.trim()
          : null;
    } on FormatException {
      return null;
    }
  }
}
