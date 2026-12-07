import 'package:intl/intl.dart';

// Fix: DateTime.toString() incluye hora; la UI de remisiones solo debe mostrar fecha.
final _fechaSinHora = DateFormat('dd/MM/yyyy');
// Fix: timestamp de publicaciones de seguimiento (mock Novedades).
final _fechaSeguimiento = DateFormat("d MMM yyyy • h:mm a", 'es');
// Fix: seguimientos del backend traen solo fecha (fecha_crea), sin hora.
final _fechaSeguimientoSinHora = DateFormat('d MMM yyyy', 'es');
// Fix: fecha+hora bajo el título de cada paso de instalación (tras Registrar).
final _fechaHoraInstalacion = DateFormat('dd/MM/yyyy HH:mm:ss');
// Fix: fecha_firma_transportador / fecha_firma_recibe_obra bajo el label de firma.
final _fechaHoraFirma = DateFormat('dd/MM/yyyy HH:mm');

String formatearFechaSinHora(DateTime fecha) => _fechaSinHora.format(fecha);

String formatearFechaSeguimiento(DateTime fecha) =>
    _fechaSeguimiento.format(fecha);

String formatearFechaSeguimientoSinHora(DateTime fecha) =>
    _fechaSeguimientoSinHora.format(fecha);

String formatearFechaHoraInstalacion(DateTime fecha) =>
    _fechaHoraInstalacion.format(fecha);

String formatearFechaHoraFirma(DateTime fecha) => _fechaHoraFirma.format(fecha);
