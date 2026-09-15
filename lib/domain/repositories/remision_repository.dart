import 'package:skala/domain/entities/remision.dart';

abstract class RemisionRepository {
  // Fix: listado ligado al contrato (query consecutivo_obra).
  Future<List<Remision>> fetchRemisiones({required String consecutivoObra});

  // Fix: listado de remisiones del conductor logueado (query identificacion_conductor).
  Future<List<Remision>> fetchRemisionesPorConductor({
    required String identificacion,
  });
}
