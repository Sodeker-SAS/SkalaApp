import 'package:intl/intl.dart';

// Fix: DateTime.toString() incluye hora; la UI de remisiones solo debe mostrar fecha.
final _fechaSinHora = DateFormat('dd/MM/yyyy');
// Fix: timestamp de publicaciones de seguimiento (mock Novedades).
final _fechaSeguimiento = DateFormat("d MMM yyyy • h:mm a", 'es');

String formatearFechaSinHora(DateTime fecha) => _fechaSinHora.format(fecha);

String formatearFechaSeguimiento(DateTime fecha) =>
    _fechaSeguimiento.format(fecha);
