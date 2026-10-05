import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';

class SeguimientoRemoteDatasource {
  SeguimientoRemoteDatasource({
    required AuthorizedRequest authorized,
    ApiClient? apiClient,
  }) : _authorized = authorized,
       _apiClient = apiClient ?? ApiClient();

  static const int _trackingTypeComment = 1;
  static const String _imageDataUriPrefix = 'data:image/jpeg;base64,';

  // Fix: cada petición renueva el token si venció y reintenta una vez ante
  // 401 (AuthorizedRequest); antes iba con el token tal cual estuviera.
  final AuthorizedRequest _authorized;
  final ApiClient _apiClient;

  Future<void> enviarPublicacion({
    required String projectCode,
    required String description,
    required List<SeguimientoAttachment> attachments,
    // Fix: si viene, el seguimiento se registra en la remisión (no en la obra).
    String? remisionCode,
  }) async {
    final remision = remisionCode?.trim() ?? '';
    final obra = projectCode.trim();

    if (remision.isEmpty && obra.isEmpty) {
      throw const ValidationException(
        'La publicación no tiene obra ni remisión asociada',
      );
    }
    // Fix: el backend exige descripcion aunque haya adjuntos.
    if (description.trim().isEmpty) {
      throw const ValidationException('La descripción es obligatoria');
    }

    // Fix: contrato real del backend para subir seguimientos.
    final uri = _apiClient.resolve('/api/v1/seguimientos/instalacion');

    await _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.post(
          uri,
          token: token,
          body: {
            // Fix: el backend pide código de obra O de remisión, no ambos.
            if (remision.isNotEmpty)
              'codigo_remision': remision
            else
              'codigo_obra': obra,
            'tipo_seguimiento': _trackingTypeComment,
            'descripcion': description,
            'adjuntos': [
              for (final attachment in attachments)
                {
                  'nombre': attachment.fileName,
                  'contenido':
                      '$_imageDataUriPrefix${attachment.base64Content}',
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
      ),
    );
  }

  static String _mensajeValidacion(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final errors = decoded['errors'];
        if (errors is Map) {
          for (final messages in errors.values) {
            if (messages is List && messages.isNotEmpty) {
              final first = '${messages.first}'.trim();
              if (first.isNotEmpty) return first;
            }
          }
        }
        final message = decoded['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } catch (e) {
      AppLogger.instance.warning(
        'Cuerpo de error no parseable: $e',
        tag: 'Seguimiento',
      );
    }
    return 'Error de validación al enviar la publicación';
  }
}
