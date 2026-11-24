import 'package:material_ui/material_ui.dart';

class AppColor {}

final class AppColors {
  static Color primary = const Color(0xFF405189);
  static Color secondary = const Color(0xFF3577f1);
  static Color success = const Color(0xFF0ab39c);
  static Color info = const Color(0xFF299cdb);
  static Color warning = const Color(0xFFf7b84b);
  static Color danger = const Color(0xFFf06548);

  ///////////////////////////////////////////////////////

  static Color background = Colors.white;
  static Color textBlack = Colors.black;
  static Color textGrey = Colors.grey[600]!;
  static Color textWhite = Colors.white;

  // Refactor: colores Fecha Qx — texto sobre primary y fondo del día "hoy".
  /// Texto sobre fondos primary (cabecera Fecha Qx, botones).
  static Color colortextofondo = Colors.white;

  /// Fondo del día "hoy" en el calendario Fecha Qx (#E3F2FD).
  static Color fechaQxTodayBackground = const Color(0xFFE3F2FD);
  static Color remisionBodyBackground = const Color(0xFFF3F4F8);

  // Fix: fondo gris claro de campos bloqueados (remisión firmada/recibida).
  static Color lockedFieldFill = Colors.grey.shade200;
  static Color lockedFieldBorder = Colors.grey.shade400;
}
