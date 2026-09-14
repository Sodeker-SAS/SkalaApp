import 'dart:convert';

import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';

class SeguimientoRemoteDatasource {
  SeguimientoRemoteDatasource({
    required AuthSessionStore sessionStore,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _apiClient = apiClient ?? ApiClient();

  final AuthSessionStore _sessionStore;
  final ApiClient _apiClient;

  Future<void> enviarPublicacion({
    required String id,
    required String texto,
    required List<String> codigosRemision,
    required DateTime fecha,
    required List<String> imagenesBase64,
  }) async {
    final token = ApiClient.requireToken(_sessionStore);

    if (texto.trim().isEmpty && imagenesBase64.isEmpty) {
      throw const ValidationException(
        'La publicación debe tener texto o al menos una imagen',
      );
    }

    // Fix: ruta provisional, pendiente de contrato real de backend.
    final uri = _apiClient.resolve('/api/v1/seguimiento/publicaciones');

    await _apiClient.send(
      request: () => _apiClient.post(
        uri,
        token: token,
        body: {
          'id': id,
          'texto': texto,
          'codigos_remision': codigosRemision,
          'fecha': fecha.toIso8601String(),
          'imagenes_base64': imagenesBase64,
        },
      ),
      logTag: 'Seguimiento',
      logMessage: 'Error de red enviando publicación de seguimiento',
      onResponse: (response) {
        ApiClient.ensureAuthorized(response);
        if (response.statusCode == 422) {
          throw ValidationException(_mensajeValidacion(response.body));
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw NetworkException(
            'No se pudo enviar la publicación (${response.statusCode})',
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
    } catch (_) {
      // Cuerpo no era JSON válido; se usa el mensaje genérico de abajo.
    }
    return 'Error de validación al enviar la publicación';
  }
}
