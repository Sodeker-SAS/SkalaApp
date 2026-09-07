import 'package:skala/core/text/display_text_normalizer.dart';

class Obra {
  final String nombreobra;
  final DateTime fechaCreacion;
  final String direccion;
  final String referencia;
  final String estado;

  const Obra._({
    required this.nombreobra,
    required this.fechaCreacion,
    required this.direccion,
    required this.referencia,
    required this.estado,
  });

  // Fix: nombres y direcciones en mayúsculas al crear la entidad (mock, API o DB).
  factory Obra({
    required String nombreobra,
    required DateTime fechaCreacion,
    required String direccion,
    required String referencia,
    required String estado,
  }) {
    return Obra._(
      nombreobra: normalizeDisplayText(nombreobra),
      fechaCreacion: fechaCreacion,
      direccion: normalizeDisplayText(direccion),
      referencia: normalizeDisplayText(referencia),
      estado: estado,
    );
  }
}
