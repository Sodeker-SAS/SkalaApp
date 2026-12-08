import 'package:skala/core/text/display_text_normalizer.dart';

class Obra {
  final String nombreobra;
  final DateTime fechaCreacion;
  final String direccion;
  final String referencia;
  final String estado;
  // Fix: el API la manda aparte de direccion; se conserva sola para no
  // depender de volver a separarla del string ya fusionado para mostrar.
  final String ciudad;
  // Fix: viene del API (total_remisiones); se muestra como pendientes en la tarjeta.
  final int totalRemisiones;

  const Obra._({
    required this.nombreobra,
    required this.fechaCreacion,
    required this.direccion,
    required this.referencia,
    required this.estado,
    required this.ciudad,
    required this.totalRemisiones,
  });

  // Fix: nombres y direcciones en mayúsculas al crear la entidad (mock, API o DB).
  factory Obra({
    required String nombreobra,
    required DateTime fechaCreacion,
    required String direccion,
    required String referencia,
    required String estado,
    String ciudad = '',
    int totalRemisiones = 0,
  }) {
    return Obra._(
      nombreobra: normalizeDisplayText(nombreobra),
      fechaCreacion: fechaCreacion,
      direccion: normalizeDisplayText(direccion),
      referencia: normalizeDisplayText(referencia),
      estado: estado,
      ciudad: normalizeDisplayText(ciudad),
      totalRemisiones: totalRemisiones,
    );
  }
}
