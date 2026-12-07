import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/entities/recibido_estado.dart';
import 'package:skala/presentation/theme/app_color.dart';

class RecibidoEstadoColorUtils {
  static Color colorDe(RecibidoEstado estado) {
    return switch (estado) {
      RecibidoEstado.vacio => AppColors.primary,
      RecibidoEstado.coincide => AppColors.success,
      RecibidoEstado.noCoincide || RecibidoEstado.invalido => AppColors.danger,
    };
  }
}
