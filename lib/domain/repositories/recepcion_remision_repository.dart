import 'package:skala/domain/entities/etiqueta_recepcion.dart';
import 'package:skala/domain/entities/recepcion_registrada.dart';

abstract class RecepcionRemisionRepository {
  Future<void> enviarRecepcion({
    required String codigoRemision,
    required List<EtiquetaRecepcion> etiquetas,
    // Fix: observaciones del tab DETALLES → encabezado.observacion en backend.
    String observacion = '',
  });

  // Fix: soporte para purga por antigüedad (7 días), igual que instalación.
  Future<void> marcarSincronizado(String codigoRemision);

  Future<List<String>> listarRemisionesGuardadas();

  Future<RecepcionRegistrada?> leerRegistrada(String codigoRemision);

  Future<void> eliminar(String codigoRemision);
}
