import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/user_role.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/accion_escaneo.dart';
import 'package:skala/presentation/utils/menu_hero_item.dart';
import 'package:skala/presentation/widgets/menu_bottom_actions.dart';
import 'package:skala/presentation/widgets/menu_drawer.dart';
import 'package:skala/presentation/widgets/menu_hero_tile.dart';
import 'package:skala/presentation/widgets/opciones_escaneo_sheet.dart';

// Refactor: page solo UI; sync y logout viven en MenuScope.
class MenuPage extends StatelessWidget {
  MenuPage({
    super.key,
    required this.onCerrarSesion,
    this.rol,
    this.nombreUsuario,
  });

  final Future<void> Function() onCerrarSesion;
  // Fix: rol conductor ve "Remisiones" en vez de "Obras" (aún no hay instaladores).
  final String? rol;
  final String? nombreUsuario;

  final _titleColor = AppColors.textBlack;
  final _subtitleColor = AppColors.textGrey;

  // Fix: elegir Recibir/Instalar antes de abrir la cámara (ya no se pregunta tras leer el QR).
  Future<void> _abrirEscaner(BuildContext context) async {
    final recibir = await showModalBottomSheet<bool>(
      context: context,
      // Fix: se puede cerrar tocando fuera o deslizando, sin elegir opción.
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => OpcionesEscaneoSheet(
        onRecibir: () => Navigator.of(sheetContext).pop(true),
        onInstalar: () => Navigator.of(sheetContext).pop(false),
      ),
    );
    if (recibir == null || !context.mounted) return;

    context.push(
      '/scaner',
      extra: recibir ? AccionEscaneo.recibir : AccionEscaneo.instalar,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxW = size.width > 520 ? 400.0 : double.infinity;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        // Fix: fondo blanco; en iOS light → hora/batería en negro.
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        drawer: MenuDrawer(
          nombreUsuario: nombreUsuario,
          rol: rol,
          item: _menuItems(context, rol).first,
          onCerrarSesion: onCerrarSesion,
        ),
        body: Stack(
          children: [
            /*Positioned.fill(
              child: Image.asset(
                'assets/fondo_blanco.png',
                // Fix: cover forzaba a llenar alto+ancho y "hacía zoom"; fitWidth
                // respeta la escala natural del ancho, sin recortar de más.
                fit: BoxFit.fitWidth,
                alignment: Alignment.topCenter,
              ),
            ),*/
            LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: SafeArea(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              const SizedBox(height: 80),
                              const Center(child: _MenuLogo()),
                              const SizedBox(height: 16),
                              Center(
                                child: Container(
                                  width: 36,
                                  height: 3,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary,
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 28,
                                ),
                                child: Column(
                                  children: [
                                    Text(
                                      '¡Bienvenido!',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize:
                                            AppFontSizes.display *
                                            context.fontScale,
                                        fontWeight: FontWeight.w700,
                                        color: _titleColor,
                                        height: 1.15,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      'Accede al módulo principal del sistema',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize:
                                            AppFontSizes.body *
                                            context.fontScale,
                                        color: _subtitleColor,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: maxW),
                                child: Builder(
                                  builder: (context) {
                                    final items = _menuItems(context, rol);
                                    return Column(
                                      children: [
                                        for (
                                          var i = 0;
                                          i < items.length;
                                          i++
                                        ) ...[
                                          if (i > 0) const SizedBox(height: 16),
                                          MenuHeroTile(item: items[i]),
                                        ],
                                      ],
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
            // Fix: al final del Stack para quedar arriba y recibir el toque antes
            // que el SingleChildScrollView (opaco en toda su área para el drag).
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 12, top: 8),
                  child: Builder(
                    builder: (context) => IconButton(
                      onPressed: () => Scaffold.of(context).openDrawer(),
                      icon: Icon(
                        Icons.menu_rounded,
                        size: 25 * context.fontScale,
                        color: AppColors.textBlack,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: _esConductor(rol)
            ? null
            : MenuScanerButton(onTap: () => _abrirEscaner(context)),
      ),
    );
  }
}

class _MenuLogo extends StatelessWidget {
  const _MenuLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      height: 88,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(14)),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Image.asset('assets/logo_blanco_skala.png', fit: BoxFit.contain),
    );
  }
}

// Fix: comparación normalizada; el rol viene tal cual lo envía el backend.
bool _esConductor(String? rol) => UserRole.fromRaw(rol) == UserRole.driver;

List<MenuHeroItem> _menuItems(BuildContext context, String? rol) {
  if (_esConductor(rol)) {
    return [
      MenuHeroItem(
        title: 'Remisiones',
        subtitle: 'Ver tus remisiones asignadas',
        icon: Icons.receipt_long_rounded,
        onTap: () => context.push('/mis_remisiones'),
      ),
    ];
  }
  return [
    MenuHeroItem(
      title: 'Obras',
      subtitle: 'Ver tus obras asignadas',
      icon: Icons.apartment_rounded,
      onTap: () => context.push('/listado_obras'),
    ),
  ];
}
