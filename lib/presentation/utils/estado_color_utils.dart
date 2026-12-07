import 'dart:ui';

import 'package:skala/domain/entities/estado_noconformidad.dart';
import 'package:skala/domain/entities/estado_obra.dart';
import 'package:skala/domain/entities/estado_remision.dart';
import 'package:skala/presentation/theme/app_color.dart';

class EstadoColorUtils {
  static Color colorEstados(String estado) {
    return colorEstadoRemision(EstadoRemision.fromString(estado));
  }

  // Fix: colores para enum ampliado; recibidoobra hereda success de ex-finalizado.
  static Color colorEstadoRemision(EstadoRemision estado) {
    return switch (estado) {
      EstadoRemision.todos => AppColors.primary,
      EstadoRemision.borrador => AppColors.textGrey,
      EstadoRemision.creado => AppColors.info,
      EstadoRemision.despachado => AppColors.secondary,
      EstadoRemision.enTransito => AppColors.warning,
      EstadoRemision.recibidoobra => AppColors.success,
      EstadoRemision.anulado => AppColors.danger,
    };
  }
}

class EstadoObraColorUtils {
  static Color colorEstadosObra(String estado) {
    return switch (EstadoObra.fromString(estado)) {
      // Fix: color del chip TODAS; solo UI de filtro, no estado real de obra.
      EstadoObra.todos => AppColors.primary,
      EstadoObra.creado => AppColors.info,
      EstadoObra.radicado => AppColors.warning,
      EstadoObra.finalizado => AppColors.success,
      EstadoObra.anulado => AppColors.danger,
    };
  }
}

class EstadoNoconformidadColorUtils {
  // Fix: 1 = no resuelto (danger), 2 = resuelto (success); no mostrar número crudo.
  static Color colorDe(EstadoNoconformidad estado) {
    return switch (estado) {
      EstadoNoconformidad.noResuelto => AppColors.danger,
      EstadoNoconformidad.resuelto => AppColors.success,
    };
  }
}
