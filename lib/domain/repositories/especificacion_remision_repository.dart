import 'package:skala/domain/entities/especificacion_remision.dart';

abstract class EspecificacionRemisionRepository {
  Future<List<EspecificacionRemision>> fetchSpecifications({
    String? obraCode,
    String? remissionCode,
  });
}
