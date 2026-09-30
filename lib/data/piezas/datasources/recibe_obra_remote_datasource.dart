import 'dart:convert';

import 'package:skala/core/auth/auth_session_store.dart';
import 'package:skala/core/auth/ensure_remote_session.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/network/api_client.dart';
import 'package:skala/domain/entities/recepcion_pieza.dart';

/// Fix: POST /api/v1/piezas/recibe-obra; las piezas se agrupan por OP y
/// estado_recibe_obra (una OP puede ir dos veces: piezas en 1 y piezas en 0).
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
    final body = <String, dynamic>{'ordenes': _groupByOrderAndState(piezas)};

    Future<void> send(String token) => _apiClient.send(
      request: () => _apiClient.post(uri, token: token, body: body),
      logTag: 'RecibeObra',
      logMessage: 'Error de red enviando recepción de piezas',
      onResponse: (response) {
        ApiClient.ensureAuthorized(response);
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

  static List<Map<String, dynamic>> _groupByOrderAndState(
    List<RecepcionPieza> piezas,
  ) {
    final grouped = <(String, int), List<int>>{};
    for (final pieza in piezas) {
      final state = pieza.isReceivedAtSite ? 1 : 0;
      grouped.putIfAbsent((pieza.productionOrder, state), () => []).add(
        pieza.piece,
      );
    }
    return [
      for (final entry in grouped.entries)
        {
          'orden_produccion': entry.key.$1,
          'piezas': entry.value..sort(),
          'estado_recibe_obra': entry.key.$2,
        },
    ];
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
    return 'Error de validación al enviar la recepción';
  }
}
