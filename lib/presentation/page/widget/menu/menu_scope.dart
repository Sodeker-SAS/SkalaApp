import 'package:flutter/material.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/presentation/page/widget/menu/menu_page.dart';

// Fix: scope de sync + logout separado de la UI del menú (≤300 líneas).
class MenuScope extends StatefulWidget {
  const MenuScope({super.key});

  @override
  State<MenuScope> createState() => _MenuScopeState();
}

class _MenuScopeState extends State<MenuScope> {
  @override
  void initState() {
    super.initState();
    _iniciarSyncCache();
    _purgarInstalacionesCompletadas();
    _purgarFirmasCompletadas();
    _purgarRecepcionesCompletadas();
    _purgarPublicacionesSeguimientoCompletadas();
  }

  Future<void> _purgarPublicacionesSeguimientoCompletadas() async {
    try {
      final eliminadas =
          await createPurgarPublicacionesSeguimientoCompletadas()();
      if (eliminadas > 0) {
        AppLogger.instance.info(
          'Purga seguimiento: $eliminadas eliminadas',
          tag: 'SyncCache',
        );
      }
    } catch (e, st) {
      AppLogger.instance.error(
        'Purga seguimiento falló',
        error: e,
        stackTrace: st,
        tag: 'SyncCache',
      );
    }
  }

  Future<void> _iniciarSyncCache() async {
    try {
      final result = await createSincronizarCacheLectura()();
      if (result.skipped) return;
      AppLogger.instance.info(
        'Sync menú: obras=${result.obras} '
        'sinConsecutivo=${result.omitidasSinConsecutivo}',
        tag: 'SyncCache',
      );
    } catch (e, st) {
      AppLogger.instance.error(
        'Sync lectura falló',
        error: e,
        stackTrace: st,
        tag: 'SyncCache',
      );
    }
  }

  Future<void> _purgarInstalacionesCompletadas() async {
    try {
      final eliminadas = await createPurgarInstalacionesCompletadas()();
      if (eliminadas > 0) {
        AppLogger.instance.info(
          'Purga instalación: $eliminadas eliminadas',
          tag: 'SyncCache',
        );
      }
    } catch (e, st) {
      AppLogger.instance.error(
        'Purga instalación falló',
        error: e,
        stackTrace: st,
        tag: 'SyncCache',
      );
    }
  }

  Future<void> _purgarFirmasCompletadas() async {
    try {
      final eliminadas = await createPurgarFirmasCompletadas()();
      if (eliminadas > 0) {
        AppLogger.instance.info(
          'Purga firma: $eliminadas eliminadas',
          tag: 'SyncCache',
        );
      }
    } catch (e, st) {
      AppLogger.instance.error(
        'Purga firma falló',
        error: e,
        stackTrace: st,
        tag: 'SyncCache',
      );
    }
  }

  Future<void> _purgarRecepcionesCompletadas() async {
    try {
      final eliminadas = await createPurgarRecepcionesCompletadas()();
      if (eliminadas > 0) {
        AppLogger.instance.info(
          'Purga recepción: $eliminadas eliminadas',
          tag: 'SyncCache',
        );
      }
    } catch (e, st) {
      AppLogger.instance.error(
        'Purga recepción falló',
        error: e,
        stackTrace: st,
        tag: 'SyncCache',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cerrarSesion = createCerrarSesionUseCase();
    final sesion = sesionActual();
    return MenuPage(
      onCerrarSesion: cerrarSesion.call,
      rol: sesion?.rol,
      nombreUsuario: sesion?.nombre,
    );
  }
}
