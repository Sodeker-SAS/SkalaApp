import 'package:package_info_plus/package_info_plus.dart';

// Fix: version leída del build (pubspec.yaml) en vez de un string hardcodeado.
class AppVersion {
  AppVersion._();

  static String _value = '';

  static Future<void> load() async {
    final info = await PackageInfo.fromPlatform();
    _value = info.version;
  }

  static String get value => _value;
}
