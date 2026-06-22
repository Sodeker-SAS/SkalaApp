import 'package:skala/domian/entities/remision.dart';

abstract class RemisionRepository {
  Future<List<Remision>> fetchRemisiones();
}
