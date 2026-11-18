import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';

// Fix: más recientes primero; fecha_crea no trae hora → desempate por código.
// Compartido por los listados de obra y de remisión.
List<SeguimientoObra> sortSeguimientosNewestFirst(List<SeguimientoObra> items) {
  return [...items]..sort((a, b) {
    final byDate = (b.createdAt ?? DateTime(0)).compareTo(
      a.createdAt ?? DateTime(0),
    );
    return byDate != 0 ? byDate : b.code.compareTo(a.code);
  });
}
