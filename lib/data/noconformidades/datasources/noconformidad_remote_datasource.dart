import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_attachment.dart';

class NoconformidadRemoteDatasource {
  NoconformidadRemoteDatasource({
    required AuthorizedRequest authorized,
    ApiClient? apiClient,
  }) : _authorized = authorized,
       _apiClient = apiClient ?? ApiClient();

  // Fix: cada petición renueva el token si venció y reintenta una vez ante
  // 401 (AuthorizedRequest); antes iba con el token tal cual estuviera.
  final AuthorizedRequest _authorized;
  final ApiClient _apiClient;

  static const String _imageDataUriPrefix = 'data:image/jpeg;base64,';
  static final _fechaFormat = DateFormat('yyyy-MM-dd HH:mm');

  // Fix: contrato real POST /novedades/instalacion (antes ruta provisional).
  // Adjuntos con el mismo formato que seguimientos (nombre + data URI).
  Future<void> enviarNoconformidad({
    required String productionOrder,
    required DateTime fecha,
    required String descripcion,
    required List<SeguimientoAttachment> attachments,
    List<int> pieces = const [],
  }) async {
    final uri = _apiClient.resolve('/api/v1/novedades/instalacion');
    await _authorized.run(
      (token) => _apiClient.send(
        request: () => _apiClient.post(
          uri,
          token: token,
          body: {
            'orden_produccion': productionOrder,
            'fecha': _fechaFormat.format(fecha),
            'descripcion': descripcion,
            // Fix: 'piezas' solo en NC desde recepción; las del escáner siguen
            // sin enviarlo (la pieza queda en Noconformidad.piece).
            if (pieces.isNotEmpty) 'piezas': pieces,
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
      ),
    );
  }

  // Fix: el backend responde "Error de validación." genérico y el detalle
  // real viene en `errors` (ej. "El código de la orden de producción es
  // obligatorio."); se muestran esos mensajes.
  static String _mensajeValidacion(String body) {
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
