import 'package:flutter/material.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/presentation/page/menu_page.dart';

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
    // Fix: precarga offline al entrar al menú; sin banner UI.
    _iniciarSyncCache();
  }

  Future<void> _iniciarSyncCache() async {
    try {
      final result = await createSincronizarCacheLectura()();
      if (result.skipped) return;
      AppLogger.instance.info(
        'Sync menú: obras=${result.obras} remisiones=${result.remisiones} '
        'detalles=${result.detalles} sinConsecutivo=${result.omitidasSinConsecutivo}',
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

  @override
  Widget build(BuildContext context) {
    final cerrarSesion = createCerrarSesionUseCase();
    return MenuPage(onCerrarSesion: cerrarSesion.call);
  }
}
