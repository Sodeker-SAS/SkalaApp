import 'dart:convert';

import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/api_client.dart';

class NoconformidadRemoteDatasource {
  NoconformidadRemoteDatasource({
    required AuthSessionStore sessionStore,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _apiClient = apiClient ?? ApiClient();

  final AuthSessionStore _sessionStore;
  final ApiClient _apiClient;

  Future<void> enviarNoconformidad({
    required String op,
    required String referencia,
    required String descripcion,
    required String detalle,
    required String articulos,
    required String observacion,
    required int estadoCode,
    required List<String> imagenesBase64,
  }) async {
    final token = ApiClient.requireToken(_sessionStore);
    // Fix: ruta provisional, pendiente de contrato real de backend.
    final uri = _apiClient.resolve('/api/v1/noconformidades');
    await _apiClient.send(
      request: () => _apiClient.post(
        uri,
        token: token,
        body: {
          'op': op,
          'referencia': referencia,
          'descripcion': descripcion,
          'detalle': detalle,
          'articulos': articulos,
          'observacion': observacion,
          'estado': estadoCode,
          'imagenes_base64': imagenesBase64,
        },
      ),
      logTag: 'Noconformidad',
      logMessage: 'Error de red enviando no conformidad',
      onResponse: (response) {
        ApiClient.ensureAuthorized(response);
        if (response.statusCode == 422) {
          throw ValidationException(_mensajeValidacion(response.body));
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw NetworkException(
            'No se pudo enviar la no conformidad (${response.statusCode})',
          );
        }
      },
    );
  }

  static String _mensajeValidacion(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } catch (e) {
      AppLogger.instance.warning(
        'Cuerpo de error no parseable: $e',
        tag: 'Noconformidad',
      );
    }
    return 'Error de validación al enviar la no conformidad';
  }
}
