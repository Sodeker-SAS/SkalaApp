import 'dart:convert';

import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/domain/entities/avance_instalacion_pieza.dart';

/// Fix: POST /api/v1/orden-produccion/{op}/pieza/{pieza}/porcentaje-instalacion
/// (reemplaza /etiqueta/{codigo}/porcentaje-instalacion, que iba por OP).
class InstalacionPiezaRemoteDatasource {
  InstalacionPiezaRemoteDatasource({
    required AuthSessionStore sessionStore,
    required EnsureRemoteSession ensureRemoteSession,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _ensureRemoteSession = ensureRemoteSession,
       _apiClient = apiClient ?? ApiClient();

  final AuthSessionStore _sessionStore;
  final EnsureRemoteSession _ensureRemoteSession;
  final ApiClient _apiClient;

  Future<void> enviarAvance(AvanceInstalacionPieza avance) async {
    final op = avance.productionOrder.trim();
    if (op.isEmpty || avance.piece <= 0) {
      throw const ValidationException('Falta la OP o la pieza de instalación');
    }

    final uri = _apiClient.resolve(
      '/api/v1/orden-produccion/${Uri.encodeComponent(op)}'
      '/pieza/${avance.piece}/porcentaje-instalacion',
    );
    final body = <String, dynamic>{
      'porcentaje_instalacion': avance.percentage,
      'estado_instalacion': avance.status,
      'proceso_instalacion': avance.steps,
    };

    Future<void> send(String token) => _apiClient.send(
      request: () => _apiClient.post(uri, token: token, body: body),
      logTag: 'InstalacionPieza',
      logMessage: 'Error de red enviando porcentaje de instalación',
      onResponse: (response) {
        ApiClient.ensureAuthorized(response);
        if (response.statusCode == 404) {
          throw const ValidationException('Pieza no encontrada');
        }
        if (response.statusCode == 422) {
          throw ValidationException(_validationMessage(response.body));
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw NetworkException(
            'No se pudo enviar el porcentaje (${response.statusCode})',
          );
        }
      },
    );

    try {
      await send(ApiClient.requireToken(_sessionStore));
    } on AuthException {
      // Fix: 401 con token "vigente" local → reautenticar y reintentar una vez.
      final renewed = await _ensureRemoteSession.forzarRenovacion();
      if (!renewed) rethrow;
      await send(ApiClient.requireToken(_sessionStore));
    }
  }

  static String _validationMessage(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final message = decoded['message'];
        if (message is String && message.isNotEmpty) return message;
      }
    } on FormatException {
      // Cuerpo no era JSON válido; se usa el mensaje genérico de abajo.
    }
    return 'Error de validación al enviar el porcentaje';
  }
}
