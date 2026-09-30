import 'package:skala/domain/entities/remision.dart';

abstract class RemisionRepository {
  // Fix: listado ligado al contrato (query consecutivo_obra).
  Future<List<Remision>> fetchRemisiones({required String consecutivoObra});

  // Fix: listado de remisiones del conductor logueado (query identificacion_conductor).
  Future<List<Remision>> fetchRemisionesPorConductor({
    required String identificacion,
  });

  // Fix: remisión cacheada del conductor por código (null si no está en cache).
  Future<Remision?> findCachedByCode(String remisionCode);
}
