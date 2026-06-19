import 'dart:ui';

import 'package:skala/domian/entities/estado_remision.dart';
import 'package:skala/presentation/theme/app_color.dart';

class EstadoColorUtils {
  static Color colorEstados(String estado) {
    return switch (EstadoRemision.fromString(estado)) {
      EstadoRemision.creado => AppColors.info,
      EstadoRemision.enTransito => AppColors.warning,
      EstadoRemision.finalizado => AppColors.success,
      EstadoRemision.anulado => AppColors.danger,
    };
  }
}
