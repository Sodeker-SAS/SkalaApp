import 'package:skala/core/text/display_text_normalizer.dart';

class Remision {
  final String codigoRemision;
  final DateTime fechaRemision;
  final int estadoRemision;

  const Remision._({
    required this.codigoRemision,
    required this.fechaRemision,
    required this.estadoRemision,
  });

  // Fix: código de remisión normalizado al crear la entidad (mock, API o DB).
  factory Remision({
    required String codigoRemision,
    required DateTime fechaRemision,
    required int estadoRemision,
  }) {
    return Remision._(
      codigoRemision: normalizeDisplayText(codigoRemision),
      fechaRemision: fechaRemision,
      estadoRemision: estadoRemision,
    );
  }
}
