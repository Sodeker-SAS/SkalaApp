import 'dart:convert';

import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/domain/entities/etiqueta_recepcion.dart';

class RecepcionRemoteDatasource {
  RecepcionRemoteDatasource({
    required AuthSessionStore sessionStore,
    required EnsureRemoteSession ensureRemoteSession,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _ensureRemoteSession = ensureRemoteSession,
       _apiClient = apiClient ?? ApiClient();

  final AuthSessionStore _sessionStore;
  final EnsureRemoteSession _ensureRemoteSession;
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
      throw const ValidationException(
        'No hay artículos recibidos para enviar',
      );
    }

    final uri = _apiClient.resolve('/api/v1/remision/$codigo/recepcion');

    // Fix: la observación viaja con firma_transportador (POST /firmas), no aquí.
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

    try {
      await intentarEnvio(ApiClient.requireToken(_sessionStore));
    } on AuthException {
      // Fix: 401 con token "vigente" localmente → el backend invalidó la
      // sesión (p.ej. se limpió la DB); reautenticar y reintentar una sola
      // vez antes de dejar la recepción pendiente para el próximo flush.
      final renovado = await _ensureRemoteSession.forzarRenovacion();
      if (!renovado) rethrow;
      await intentarEnvio(ApiClient.requireToken(_sessionStore));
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
