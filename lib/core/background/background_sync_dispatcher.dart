import 'package:material_ui/material_ui.dart';
import 'package:skala/core/config/app_env.dart';
import 'package:skala/core/di/auth_composition.dart';
import 'package:skala/core/di/sync_composition.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:workmanager/workmanager.dart';

const backgroundSyncTaskName = 'com.example.skala.flushPendingSync';
@pragma('vm:entry-point')
void backgroundSyncCallbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    WidgetsFlutterBinding.ensureInitialized();
    try {
      await AppEnv.load();
      registerAppLogger(createAppLogger());

      await createRestaurarSesionUseCase()();
      final flushed = await flushPendingSyncNow();

      AppLogger.instance.info(
        'Background sync: $flushed pendiente(s) enviados',
        tag: 'BackgroundSync',
      );
      return await Future.value(true);
    } catch (e, st) {
      AppLogger.instance.warning(
        'Background sync falló: $e',
        tag: 'BackgroundSync',
      );
      AppLogger.instance.error(
        'Background sync',
        error: e,
        stackTrace: st,
        tag: 'BackgroundSync',
      );

      return Future.value(false);
    }
  });
}
