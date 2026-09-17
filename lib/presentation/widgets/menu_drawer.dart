import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/config/app_version.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/confirmar_cerrar_sesion.dart';
import 'package:skala/presentation/utils/menu_hero_item.dart';

// Fix: drawer lateral con perfil + único destino real (Obras/Remisiones) y salir.
class MenuDrawer extends StatelessWidget {
  const MenuDrawer({
    super.key,
    required this.nombreUsuario,
    required this.rol,
    required this.item,
    required this.onCerrarSesion,
  });

  final String? nombreUsuario;
  final String? rol;
  final MenuHeroItem item;
  final Future<void> Function() onCerrarSesion;

  String get _nombreMostrado =>
      (nombreUsuario == null || nombreUsuario!.trim().isEmpty)
      ? 'Usuario'
      : nombreUsuario!.trim();

  String get _rolMostrado {
    switch (rol?.trim().toLowerCase()) {
      case 'admin':
        return 'Administrador';
      case 'instalador':
        return 'Instalador';
      case 'conductor':
        return 'Conductor';
      default:
        return rol == null || rol!.trim().isEmpty ? 'Usuario' : rol!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Drawer(
      backgroundColor: AppColors.background,
      child: Stack(
        children: [
          /*Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 230,
            // Fix: cover + alignment bottom recorta el cielo vacío de la foto y
            // deja visible la parte del edificio (antes fitWidth mostraba de más).
            child: ClipRect(
              child: Image.asset(
                'assets/fondo_blanco.png',
                fit: BoxFit.cover,
                alignment: Alignment.bottomCenter,
              ),
            ),
          ),*/
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 45, 20, 45),
                  child: Image.asset(
                    'assets/logo_blanco_skala.png',
                    height: 48,
                    fit: BoxFit.contain,
                    alignment: Alignment.centerLeft,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 26,
                        backgroundColor: AppColors.secondary,
                        child: Icon(
                          Icons.person,
                          color: AppColors.textWhite,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _nombreMostrado,
                              style: TextStyle(
                                fontSize:
                                    AppFontSizes.subtitle * context.fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textBlack,
                              ),
                            ),
                            Text(
                              _rolMostrado,
                              style: TextStyle(
                                fontSize:
                                    AppFontSizes.caption * context.fontScale,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: _DrawerTile(
                    icon: item.icon,
                    label: item.title,
                    selected: true,
                    onTap: () {
                      Navigator.of(context).pop();
                      item.onTap();
                    },
                  ),
                ),
                const Spacer(),
                const Divider(height: 1),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
                  child: _DrawerTile(
                    icon: Icons.logout_rounded,
                    label: 'Salir',
                    color: AppColors.danger,
                    onTap: () {
                      confirmarCerrarSesion(
                        context,
                        onCerrarSesion,
                        onCancelar: () => Navigator.of(context).pop(),
                      );
                    },
                  ),
                ),
                /*Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
                  child: Text(
                    'v${AppVersion.value}',
                    style: TextStyle(
                      fontSize: 12 * context.fontScale,
                      color: AppColors.textGrey,
                    ),
                  ),
                ),*/
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 16,
                    horizontal: 20,
                  ),
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Desarrollado por ',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption * context.fontScale,
                          ),
                        ),
                        TextSpan(
                          text: 'SODEKER \n',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                            color: AppColors.textGrey,
                            fontSize: AppFontSizes.caption * context.fontScale,
                          ),
                        ),
                        TextSpan(
                          text:
                              'Version ${AppVersion.value} - Fecha: 09/17/2026',
                          style: TextStyle(
                            fontSize: AppFontSizes.caption * context.fontScale,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DrawerTile extends StatelessWidget {
  const _DrawerTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.color,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tileColor =
        color ?? (selected ? AppColors.secondary : AppColors.textBlack);
    return Material(
      color: selected
          ? AppColors.secondary.withValues(alpha: 0.1)
          : Colors.transparent,
      borderRadius: BorderRadius.circular(AppBorderRadius.value * 2),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Row(
            children: [
              Icon(icon, color: tileColor, size: 22),
              const SizedBox(width: 16),
              Text(
                label,
                style: TextStyle(
                  fontSize: AppFontSizes.subtitle * context.fontScale,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                  color: tileColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
