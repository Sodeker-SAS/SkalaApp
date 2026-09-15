import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/menu_hero_item.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/widgets/menu_background_decor.dart';
import 'package:skala/presentation/widgets/menu_hero_tile.dart';

// Refactor: page solo UI; sync y logout viven en MenuScope.
class MenuPage extends StatelessWidget {
  MenuPage({super.key, required this.onCerrarSesion, this.rol});

  final Future<void> Function() onCerrarSesion;
  // Fix: rol conductor ve "Remisiones" en vez de "Obras" (aún no hay instaladores).
  final String? rol;

  final _titleColor = AppColors.textBlack;
  final _subtitleColor = AppColors.textGrey;

  // Fix: BuildContext como parámetro; StatelessWidget no tiene context ni mounted.
  Future<void> _confirmarCerrarSesion(BuildContext context) async {
    final confirmado = await AppAlertDialog.showConfirmacion(
      context: context,
      titulo: '¿Cerrar sesión?',
      mensaje: '¿Desea cerrar sesión?',
      cancelarTexto: 'Cancelar',
      confirmarTexto: 'Cerrar sesión',
      iconAsset: 'assets/icons/alerta.svg',
    );
    if (!context.mounted) return;
    if (confirmado != true) return;

    await onCerrarSesion();
    if (context.mounted) {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final maxW = size.width > 520 ? 400.0 : double.infinity;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          children: [
            const Positioned.fill(child: MenuBackgroundDecor()),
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
                                      'Bienvenido',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(
                                        fontSize: 28 * context.fontScale,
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
                                        fontSize: 14 * context.fontScale,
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
                          Padding(
                            padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                            child: Center(
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: maxW),
                                child: _LogoutBar(
                                  onTap: () => _confirmarCerrarSesion(context),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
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
bool _esConductor(String? rol) => rol?.trim().toLowerCase() == 'conductor';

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
      subtitle: 'Ver y administrar proyectos',
      icon: Icons.apartment_rounded,
      onTap: () => context.push('/listado_obras'),
    ),
  ];
}

class _LogoutBar extends StatelessWidget {
  const _LogoutBar({required this.onTap});

  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: BorderRadius.circular(0),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => onTap(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.logout_rounded,
                size: 20 * context.fontScale,
                color: AppColors.danger,
              ),
              const SizedBox(width: 10),
              Text(
                'Cerrar sesión',
                style: TextStyle(
                  fontSize: 15 * context.fontScale,
                  fontWeight: FontWeight.w600,
                  color: AppColors.danger,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
