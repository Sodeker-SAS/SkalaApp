import 'package:skala/domian/entities/remision.dart';

abstract class RemisionRepository {
  Future<List<Remision>> fetchRemisiones();

  Future<Remision?> obtenerRemisionPorCodigo(String codigo);
}
