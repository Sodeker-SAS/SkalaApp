import 'package:material_ui/material_ui.dart';

/// Configuración de una tarjeta del menú principal (textos, colores, icono, acción).
class MenuHeroItem {
  const MenuHeroItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.gradientStart,
    this.gradientEnd,
    this.accentColor,
    this.buttonLabel = 'Ingresar',
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Color? gradientStart;
  final Color? gradientEnd;
  final Color? accentColor;
  final String buttonLabel;
}
