import 'package:skala/core/text/display_text_normalizer.dart';

class Remision {
  final String codigoRemision;
  final DateTime fechaRemision;
  final int estadoRemision;
  // Fix: nombre de obra del listado "Mis remisiones" (conductor); vacío en el
  // flujo por obra, donde el nombre ya viene del objeto Obra de la ruta.
  final String nombreObra;

  const Remision._({
    required this.codigoRemision,
    required this.fechaRemision,
    required this.estadoRemision,
    required this.nombreObra,
  });

  // Fix: código de remisión normalizado al crear la entidad (mock, API o DB).
  factory Remision({
    required String codigoRemision,
    required DateTime fechaRemision,
    required int estadoRemision,
    String nombreObra = '',
  }) {
    return Remision._(
      codigoRemision: normalizeDisplayText(codigoRemision),
      fechaRemision: fechaRemision,
      estadoRemision: estadoRemision,
      nombreObra: normalizeDisplayText(nombreObra),
    );
  }
}
