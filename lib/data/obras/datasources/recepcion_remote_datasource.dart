import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domian/entities/etiqueta_recepcion.dart';

class RecepcionRemoteDatasource {
  RecepcionRemoteDatasource({
    required AuthSessionStore sessionStore,
    http.Client? client,
  }) : _sessionStore = sessionStore,
       _client = client ?? http.Client();

  final AuthSessionStore _sessionStore;
  final http.Client _client;

  Future<void> enviarRecepcion({
    required String codigoRemision,
    required List<EtiquetaRecepcion> etiquetas,
  }) async {
    final token = _sessionStore.token;
    if (token == null || token.isEmpty) {
      throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
    }

    final codigo = codigoRemision.trim();
    if (codigo.isEmpty) {
      throw const ValidationException('Código de remisión obligatorio');
    }
    if (etiquetas.isEmpty) {
      throw const ValidationException('No hay artículos recibidos para enviar');
    }

    final uri = Uri.parse(
      '${AppEnv.hostApp}/api/v1/remision/$codigo/recepcion',
    );

    try {
      final response = await _client.post(
        uri,
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode({
          'etiquetas': etiquetas
              .map(
                (e) => {
                  'codigo_producto': e.codigoProducto,
                  'cantidad_recibida': e.cantidadRecibida,
                },
              )
              .toList(),
        }),
      );

      if (response.statusCode == 401) {
        throw const AuthException('Sesión expirada. Inicia sesión de nuevo.');
      }
      if (response.statusCode == 422) {
        throw ValidationException(_mensajeValidacion(response.body));
      }
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw NetworkException(
          'No se pudo enviar la recepción (${response.statusCode})',
        );
      }
    } on AppException {
      rethrow;
    } catch (e, st) {
      AppLogger.instance.error(
        'Error de red enviando recepción',
        error: e,
        stackTrace: st,
        tag: 'Recepcion',
      );
      throw NetworkException(
        'No fue posible conectar con el servidor',
        cause: e,
      );
    }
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
