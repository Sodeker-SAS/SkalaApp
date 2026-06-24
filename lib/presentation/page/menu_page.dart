import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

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
                                child: _MenuHeroTile(
                                  onTap: () =>
                                      context.push('/listado_obras'),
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
                                  onTap: () async {
                                    await onCerrarSesion();
                                    if (context.mounted) {
                                      context.go('/login');
                                    }
                                  },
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
      width: 156,
      height: 88,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(14),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      child: Image.asset('assets/logo_blanco_skala.png', fit: BoxFit.contain),
    );
  }
}

class _MenuHeroTile extends StatelessWidget {
  const _MenuHeroTile({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;

    return Material(
      elevation: 8,
      shadowColor: AppColors.primary.withValues(alpha: 0.35),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        // Fix: Column con mainAxisSize.min crece con fontScale; antes height fija + Spacer
        // desbordaba ~22px cuando los textos escalaban en pantallas estrechas.
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 210),
          child: Ink(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [AppColors.primary, AppColors.secondary],
              ),
              borderRadius: AppBorderRadius.circular,
            ),

            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: -30,
                  bottom: -30,
                  child: Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.06),
                    ),
                  ),
                ),
                Positioned(
                  right: 8,
                  bottom: 0,
                  top: 0,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      _BuildingSilhouette(height: 90, opacity: 0.07),
                      const SizedBox(width: 4),
                      _BuildingSilhouette(height: 120, opacity: 0.1),
                      const SizedBox(width: 4),
                      _BuildingSilhouette(height: 75, opacity: 0.06),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const _MenuHeroIcon(),
                      const SizedBox(height: 18),
                      Text(
                        'Obras',
                        style: TextStyle(
                          fontSize: 26 * fontScale,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Container(
                        width: 28,
                        height: 3,
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Ver y administrar proyectos',
                        style: TextStyle(
                          fontSize: 13 * fontScale,
                          color: Colors.white.withValues(alpha: 0.9),
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: AppBorderRadius.circular,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Ingresar',
                              style: TextStyle(
                                fontSize: 14 * fontScale,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 18 * fontScale,
                              color: AppColors.primary,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuHeroIcon extends StatelessWidget {
  const _MenuHeroIcon();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 46,
      height: 46,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.18),
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.apartment_rounded, color: Colors.white, size: 24),
    );
  }
}

class _BuildingSilhouette extends StatelessWidget {
  const _BuildingSilhouette({required this.height, required this.opacity});

  final double height;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Icon(
      Icons.apartment_rounded,
      size: height,
      color: Colors.white.withValues(alpha: opacity),
    );
  }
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
