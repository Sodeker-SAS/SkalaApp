import 'package:intl/intl.dart';

// Fix: DateTime.toString() incluye hora; la UI de remisiones solo debe mostrar fecha.
final _fechaSinHora = DateFormat('dd/MM/yyyy');

String formatearFechaSinHora(DateTime fecha) => _fechaSinHora.format(fecha);
