import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:skala/core/di/app_composition.dart';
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
    // Refactor: auditoría 2026-09-25 (P2-2) — sync + purgas viven en
    // application/sync; el scope solo dispara.
    unawaited(createEjecutarMantenimientoLocal()());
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
