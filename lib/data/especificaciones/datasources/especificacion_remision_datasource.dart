import 'package:skala/domain/entities/especificacion_remision.dart';

abstract class EspecificacionRemisionDatasource {
  Future<List<EspecificacionRemision>> fetchSpecifications({
    String? obraCode,
    String? remissionCode,
  });
}
