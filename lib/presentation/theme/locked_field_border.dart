import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: borde gris de campos bloqueados (remisión firmada/recibida).
OutlineInputBorder lockedFieldBorder({BorderRadius? radius}) {
  return OutlineInputBorder(
    borderRadius: radius ?? const BorderRadius.all(Radius.circular(4)),
    borderSide: BorderSide(color: AppColors.lockedFieldBorder),
  );
}
