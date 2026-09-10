import 'package:skala/domian/entities/etiqueta_recepcion.dart';

abstract class RecepcionRemisionRepository {
  Future<void> enviarRecepcion({
    required String codigoRemision,
    required List<EtiquetaRecepcion> etiquetas,
  });
}
