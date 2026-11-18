import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:skala/core/error/app_exception.dart';

/// Fix: HOST_APP solo desde .env; data usará esto, no hardcode ni UI.
class AppEnv {
  AppEnv._();

  static Future<void> load() async {
    await dotenv.load(fileName: '.env');
  }

  static String get hostApp {
    final value = dotenv.env['HOST_APP']?.trim() ?? '';
    if (value.isEmpty) {
      throw const ValidationException('HOST_APP no está definido en .env');
    }
    // Fix: sin slash final para concatenar paths tipo /api/v1/...
    return value.endsWith('/') ? value.substring(0, value.length - 1) : value;
  }

  static String get oneSignalAppId =>
      dotenv.env['ONESIGNAL_APP_ID']?.trim() ?? '';

  static String get oneSignalRestApiKey =>
      dotenv.env['ONESIGNAL_REST_API_KEY']?.trim() ?? '';
}
