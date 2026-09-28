import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/core/network/api_client.dart';

class OnesignalPushSenderRemoteDatasource {
  OnesignalPushSenderRemoteDatasource({
    required String appId,
    required String restApikey,
    http.Client? client,
    ApiClient? apiClient,
  }) : _appId = appId,
       _restApiKey = restApikey,
       _client = client ?? http.Client(),
       _apiClient = apiClient ?? ApiClient();

  static const _tag = 'OneSignalSender';
  static const _timeout = Duration(seconds: 3);
  static final _uri = Uri.parse('https://api.onesignal.com/notifications');

  final String _appId;
  final String _restApiKey;
  final http.Client _client;
  final ApiClient _apiClient;

  Future<void> send({
    required Map<String, dynamic> target,
    required String title,
    required String message,
    Map<String, String> data = const {},
  }) async {
    if (_appId.isEmpty || _restApiKey.isEmpty) {
      throw const ValidationException(
        'ONESIGNAL_APP_ID u ONESIGNAL_REST_API_KEY no están definidos en .env',
      );
    }
    final body = <String, dynamic>{
      'app_id': _appId,
      'target_channel': 'push',
      ...target,
      'headings': {'en': title, 'es': title},
      'contents': {'en': message, 'es': message},
      if (data.isNotEmpty) 'data': data,
    };

    await _apiClient.send(
      request: () => _client
          .post(
            _uri,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              'Authorization': 'Key $_restApiKey',
            },
            body: jsonEncode(body),
          )
          .timeout(_timeout),
      logTag: _tag,
      logMessage: 'Error de red enviado push',
      onResponse: _handleResponse,
    );
  }

  void _handleResponse(http.Response response) {
    final errors = _errors(response.body);
    if (response.statusCode == 400 || response.statusCode == 403) {
      throw ValidationException('OneSignal rechazó el push: $_errors');
    }
    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NetworkException(
        'No se pudo enviar el push (${response.statusCode})',
      );
    }
    if (errors.isNotEmpty) {
      AppLogger.instance.warning('Push sin destinatarios: $errors', tag: _tag);
    }
  }

  static String _errors(String body) {
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic> && decoded['errors'] != null) {
        return decoded['errors'].toString();
      }
    } catch (e) {
      AppLogger.instance.warning('Cuerpo de push no parseable: $e', tag: _tag);
    }
    return '';
  }
}
