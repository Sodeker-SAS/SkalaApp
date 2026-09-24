import 'dart:convert';

import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';

class SeguimientoRemoteDatasource {
  SeguimientoRemoteDatasource({
    required AuthSessionStore sessionStore,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _apiClient = apiClient ?? ApiClient();

  // Fix: el backend solo maneja comentarios (tipo 1) en este endpoint.
  static const int _trackingTypeComment = 1;
  static const String _imageDataUriPrefix = 'data:image/jpeg;base64,';

  final AuthSessionStore _sessionStore;
  final ApiClient _apiClient;

  Future<void> enviarPublicacion({
    required String projectCode,
    required String description,
    required List<SeguimientoAttachment> attachments,
  }) async {
    final token = ApiClient.requireToken(_sessionStore);

    if (projectCode.trim().isEmpty) {
      throw const ValidationException('La publicación no tiene obra asociada');
    }
    if (description.trim().isEmpty && attachments.isEmpty) {
      throw const ValidationException(
        'La publicación debe tener texto o al menos una imagen',
      );
    }

    // Fix: contrato real del backend para subir seguimientos.
    final uri = _apiClient.resolve('/api/v1/seguimientos/instalacion');

    await _apiClient.send(
      request: () => _apiClient.post(
        uri,
        token: token,
        body: {
          'codigo_obra': projectCode.trim(),
          'tipo_seguimiento': _trackingTypeComment,
          'descripcion': description,
          'adjuntos': [
            for (final attachment in attachments)
              {
                'nombre': attachment.fileName,
                'contenido': '$_imageDataUriPrefix${attachment.base64Content}',
              },
          ],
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
