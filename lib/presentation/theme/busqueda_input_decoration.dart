// lib/presentation/theme/busqueda_input_decoration.dart
import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';

// Refactor: decoración compartida de campos de búsqueda (lista obras, remisiones, etc.).
InputDecoration busquedaInputDecoration(
  BuildContext context, {
  String? hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  const borderGrey = Color(0xFFD9D9D9);

  return InputDecoration(
    hintText: hintText,
    hintStyle: TextStyle(
      color: AppColors.textGrey,
      fontSize: AppFontSizes.body * context.fontScale,
    ),
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: Colors.white,
    contentPadding: const EdgeInsets.symmetric(vertical: 12),
    enabledBorder: OutlineInputBorder(
      borderRadius: AppBorderRadius.circular,
      borderSide: const BorderSide(color: borderGrey),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: AppBorderRadius.circular,
      borderSide: const BorderSide(color: borderGrey),
    ),
  );
}

InputDecoration observacionesInputDecoration(
  BuildContext context, {
  String? labelText,
  String? hintText,
  Color? fillColor,
}) {
  return InputDecoration(
    labelText: labelText,
    alignLabelWithHint: true,
    hintText: hintText,
    fillColor: fillColor,
    hintStyle: TextStyle(
      color: AppColors.textGrey,
      fontSize: AppFontSizes.body * context.fontScale,
    ),
    filled: true, // ← activa el fondo
    border: OutlineInputBorder(borderRadius: AppBorderRadius.circular),
  );
}
