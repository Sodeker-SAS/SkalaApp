import 'package:skala/domain/entities/remision.dart';

// Refactor: antes solo en app_go._onPushOpened; ahora también la usa la
// lista de notificaciones para abrir la remisión al tocar una tarjeta.
Remision? remisionFromPushData(Map<String, dynamic> data) {
  final codigo = data['codigo_remision']?.toString().trim();
  if (codigo == null || codigo.isEmpty) return null;

  final fechaRaw = data['fecha_remision']?.toString();
  final fecha = fechaRaw != null ? DateTime.tryParse(fechaRaw) : null;

  return Remision(
    codigoRemision: codigo,
    // Fix: sin fecha en el push → epoch 0 (la UI muestra "—" en vez de la fecha de hoy).
    fechaRemision: fecha ?? DateTime.fromMillisecondsSinceEpoch(0),
    estadoRemision: 0,
    nombreObra: data['nombre_obra']?.toString() ?? '',
  );
}
