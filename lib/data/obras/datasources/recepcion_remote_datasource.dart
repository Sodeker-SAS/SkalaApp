import 'dart:convert';

import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/domain/entities/etiqueta_recepcion.dart';

class RecepcionRemoteDatasource {
  RecepcionRemoteDatasource({
    required AuthSessionStore sessionStore,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _apiClient = apiClient ?? ApiClient();

  final AuthSessionStore _sessionStore;
  final ApiClient _apiClient;

  Future<void> enviarRecepcion({
    required String codigoRemision,
    required List<EtiquetaRecepcion> etiquetas,
    String observacion = '',
  }) async {
    final token = ApiClient.requireToken(_sessionStore);

    final codigo = codigoRemision.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }
    if (etiquetas.isEmpty) {
      throw const ValidationException(
        'No hay artículos recibidos para enviar',
      );
    }

    final uri = _apiClient.resolve('/api/v1/remision/$codigo/recepcion');

    // Fix: body documentado (etiquetas) + observacion del tab DETALLES (opcional).
    final body = <String, dynamic>{
      'etiquetas': etiquetas
          .map(
            (e) => {
              'codigo_producto': e.codigoProducto,
              'cantidad_recibida': e.cantidadRecibida,
            },
          )
          .toList(),
      if (observacion.trim().isNotEmpty) 'observacion': observacion.trim(),
    };

    await _apiClient.send(
      request: () => _apiClient.post(
        uri,
        token: token,
        body: body,
      ),
      logTag: 'Recepcion',
      logMessage: 'Error de red enviando recepción',
      onResponse: (response) {
        ApiClient.ensureAuthorized(response);
        if (response.statusCode == 422) {
          throw ValidationException(_mensajeValidacion(response.body));
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw NetworkException(
            'No se pudo enviar la recepción (${response.statusCode})',
          );
        }
      },
    );
  }

  // Fix: el API responde {"message": "..."} en errores de validación (422).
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
    return 'Error de validación al enviar la recepción';
  }
}
