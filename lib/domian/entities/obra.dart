import 'package:skala/core/text/display_text_normalizer.dart';

class Obra {
  final String obra;
  final DateTime fecha;
  final String direccion;
  final String referencia;
  final int estado;

  const Obra._({
    required this.obra,
    required this.fecha,
    required this.direccion,
    required this.referencia,
    required this.estado,
  });

  // Fix: nombres y direcciones en mayúsculas al crear la entidad (mock, API o DB).
  factory Obra({
    required String obra,
    required DateTime fecha,
    required String direccion,
    required String referencia,
    required int estado,
  }) {
    return Obra._(
      obra: normalizeDisplayText(obra),
      fecha: fecha,
      direccion: normalizeDisplayText(direccion),
      referencia: normalizeDisplayText(referencia),
      estado: estado,
    );
  }
}
