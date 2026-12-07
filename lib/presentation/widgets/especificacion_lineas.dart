import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/entities/especificacion_remision.dart';

// Fix: especificación en columna (vidrio, medidas, color, cantidad; la
// referencia la muestra quien usa el widget) para mezclar dentro de otras tarjetas.
class EspecificacionLineas extends StatelessWidget {
  const EspecificacionLineas({
    super.key,
    required this.specification,
    required this.style,
  });

  final EspecificacionRemision specification;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _line('Vidrio', specification.glass),
        _line(
          'Medidas',
          '${specification.length} x ${specification.width}',
        ),
        _line('Color aluminio', specification.aluminumColor),
        _line('Cantidad', '${specification.quantity}'),
      ],
    );
  }

  Widget _line(String label, String value) {
    return Text(
      '$label: $value',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: style,
    );
  }
}
