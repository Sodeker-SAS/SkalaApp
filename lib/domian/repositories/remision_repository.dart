import 'package:skala/domian/entities/remision.dart';

abstract class RemisionRepository {
  // Fix: listado ligado al contrato (query consecutivo_obra).
  Future<List<Remision>> fetchRemisiones({required String consecutivoObra});

  Future<Remision?> obtenerRemisionPorCodigo(String codigo);
}
