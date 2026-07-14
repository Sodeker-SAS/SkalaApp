import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/menu_hero_item.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/widgets/menu_hero_tile.dart';

// Refactor: scope inyecta cerrar sesión; la page solo UI y navegación.
class MenuScope extends StatelessWidget {
  const MenuScope({super.key});

  @override
  Widget build(BuildContext context) {
    final cerrarSesion = createCerrarSesionUseCase();
    return MenuPage(onCerrarSesion: cerrarSesion.call);
  }
}

class MenuPage extends StatelessWidget {
  MenuPage({super.key, required this.onCerrarSesion});

  final Future<void> Function() onCerrarSesion;

  final _titleColor = AppColors.text1;
  final _subtitleColor = AppColors.text2;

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
        // Fix: fondo fijo fuera del scroll; contenido en SingleChildScrollView con
        // minHeight para repartir espacio en pantallas altas y permitir scroll si desborda.
        body: Stack(
          children: [
            const Positioned.fill(child: _MenuBackgroundDecor()),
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
                                // Refactor: lista de MenuHeroItem; agregar opciones sin nuevos widgets.
                                child: Builder(
                                  builder: (context) {
                                    final items = _menuItems(context);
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

class _MenuBackgroundDecor extends StatelessWidget {
  const _MenuBackgroundDecor();

  @override
  Widget build(BuildContext context) {
    // Fix: clipBehavior none para blobs decorativos fuera del bounds del Stack.
    return const Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          top: -60,
          left: -50,
          child: _DecorBlob(size: 180, color: Color(0xFFE8EEF8)),
        ),
        Positioned(top: 24, right: 16, child: _DotGrid()),
      ],
    );
  }
}

class _DecorBlob extends StatelessWidget {
  const _DecorBlob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}

class _DotGrid extends StatelessWidget {
  const _DotGrid();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 72,
      height: 56,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 6,
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
        ),
        itemCount: 24,
        itemBuilder: (_, _) => Container(
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Color(0xFFD8DEE8),
          ),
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
      decoration: BoxDecoration(
        //color: AppColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Image.asset(
        'assets/logo_blanco_skala.png',
        fit: BoxFit.contain,
        //color: AppColors.primary,
      ),
    );
  }
}

// Refactor: datos del menú centralizados; cada opción solo define textos, colores y ruta.
List<MenuHeroItem> _menuItems(BuildContext context) => [
  MenuHeroItem(
    title: 'Obras',
    subtitle: 'Ver y administrar proyectos',
    icon: Icons.apartment_rounded,
    onTap: () => context.push('/listado_obras'),
  ),
  /*MenuHeroItem(
    title: 'Instalar',
    subtitle: 'Registra e informa la instalación de materiales en la obra.',
    icon: Icons.install_desktop_rounded,
    gradientStart: AppColors.secondary,
    gradientEnd: AppColors.primary,
    onTap: () => context.push('/listado_estructura'),
  ),*/
];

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
