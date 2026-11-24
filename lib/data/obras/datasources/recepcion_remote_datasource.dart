import 'dart:convert';

import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/core/network/authorized_request.dart';
import 'package:skala/domain/entities/etiqueta_recepcion.dart';

class RecepcionRemoteDatasource {
  RecepcionRemoteDatasource({
    required AuthorizedRequest authorized,
    ApiClient? apiClient,
  }) : _authorized = authorized,
       _apiClient = apiClient ?? ApiClient();

  final AuthorizedRequest _authorized;
  final ApiClient _apiClient;

  Future<void> enviarRecepcion({
    required String codigoRemision,
    required List<EtiquetaRecepcion> etiquetas,
  }) async {
    final codigo = codigoRemision.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }
    if (etiquetas.isEmpty) {
      throw const ValidationException('No hay artículos recibidos para enviar');
    }

    final uri = _apiClient.resolve('/api/v1/remision/$codigo/recepcion');

    // Fix: la observación viaja con firma_recibe_obra (POST /firmas), no aquí.
    final body = <String, dynamic>{
      'etiquetas': etiquetas
          .map(
            (e) => {
              'codigo_producto': e.codigoProducto,
              'cantidad_recibida': e.cantidadRecibida,
            },
          )
          .toList(),
    };

    Future<void> intentarEnvio(String token) => _apiClient.send(
      request: () => _apiClient.post(uri, token: token, body: body),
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

    // Fix: renovación si venció + reintento único ante 401 centralizados
    // en AuthorizedRequest (antes try/catch propio en cada datasource).
    await _authorized.run(intentarEnvio);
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
