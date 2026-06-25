import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';

abstract class DetalleRemisionGeneralRepository {
  Future<List<DetalleRemisionGeneral>> fetchDetalleRemisionGeneral();
}
