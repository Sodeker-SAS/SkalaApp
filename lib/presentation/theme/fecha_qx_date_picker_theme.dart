import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Refactor: tema compartido del CalendarDatePicker para Fecha Qx (app + diálogo).
DatePickerThemeData buildFechaQxDatePickerTheme() {
  return DatePickerThemeData(
    backgroundColor: Colors.white,
    weekdayStyle: const TextStyle(
      color: Colors.black87,
      fontWeight: FontWeight.bold,
    ),
    dayStyle: const TextStyle(
      color: Colors.black87,
      fontWeight: FontWeight.w500,
    ),
    dayForegroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.disabled)) {
        return Colors.grey.shade300;
      }
      if (states.contains(WidgetState.selected)) {
        return AppColors.colortextofondo;
      }
      return Colors.black87;
    }),
    dayBackgroundColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.selected)) {
        return AppColors.primary;
      }
      return null;
    }),
    todayForegroundColor: WidgetStateProperty.all(AppColors.primary),
    todayBackgroundColor: WidgetStateProperty.all(
      AppColors.fechaQxTodayBackground,
    ),
  );
}
