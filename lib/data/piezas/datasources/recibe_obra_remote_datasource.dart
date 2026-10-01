import 'dart:convert';

import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/data/piezas/datasources/recibe_obra_orders.dart';
import 'package:skala/domain/entities/recepcion_pieza.dart';

/// Fix: POST /api/v1/piezas/recibe-obra; un elemento por OP (ver
/// buildRecibeObraOrders).
class RecibeObraRemoteDatasource {
  RecibeObraRemoteDatasource({
    required AuthSessionStore sessionStore,
    required EnsureRemoteSession ensureRemoteSession,
    ApiClient? apiClient,
  }) : _sessionStore = sessionStore,
       _ensureRemoteSession = ensureRemoteSession,
       _apiClient = apiClient ?? ApiClient();

  final AuthSessionStore _sessionStore;
  final EnsureRemoteSession _ensureRemoteSession;
  final ApiClient _apiClient;

  Future<void> enviarRecepcion(List<RecepcionPieza> piezas) async {
    if (piezas.isEmpty) {
      throw const ValidationException('No hay piezas para enviar');
    }

    final uri = _apiClient.resolve('/api/v1/piezas/recibe-obra');
    final body = <String, dynamic>{'ordenes': buildRecibeObraOrders(piezas)};

    Future<void> send(String token) => _apiClient.send(
      request: () => _apiClient.post(uri, token: token, body: body),
      logTag: 'RecibeObra',
      logMessage: 'Error de red enviando recepción de piezas',
      onResponse: (response) {
        ApiClient.ensureAuthorized(response);
        if (response.statusCode < 200 || response.statusCode >= 300) {
          // Fix: registrar body y respuesta del rechazo para diagnosticar.
          AppLogger.instance.warning(
            'recibe-obra ${response.statusCode}: ${jsonEncode(body)} → '
            '${response.body}',
            tag: 'RecibeObra',
          );
        }
        if (response.statusCode == 422) {
          throw ValidationException(_validationMessage(response.body));
        }
        if (response.statusCode < 200 || response.statusCode >= 300) {
          throw NetworkException(
            'No se pudo enviar la recepción (${response.statusCode})',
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
        // Fix: el backend responde "Error de validación." genérico y la causa
        // real viene en `errors` (mismo formato que no conformidades).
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
    } on FormatException {
      // Cuerpo no era JSON válido; se usa el mensaje genérico de abajo.
    }
    return 'Error de validación al enviar la recepción';
  }
}
