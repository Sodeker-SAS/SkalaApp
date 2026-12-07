import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:skala/app/app_go.dart';
import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/config/app_version.dart';
import 'package:skala/core/di/auth_composition.dart';
import 'package:skala/core/di/background_sync_composition.dart';
import 'package:skala/core/di/push_composition.dart';
import 'package:skala/core/logging/app_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppEnv.load();
  await AppVersion.load();
  await initializeDateFormatting('es');
  registerAppLogger(createAppLogger());
  // Fix: antes de abrir SQLite o el push, para distinguir reinstalación.
  await clearSessionIfReinstalled();
  // Fix: se llamaba dos veces seguidas.
  await initBackgroundSync();
  await createInitPushUseCase()();
  runApp(MainApp());
}
