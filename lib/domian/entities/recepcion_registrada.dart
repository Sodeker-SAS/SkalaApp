import 'package:skala/domian/entities/etiqueta_recepcion.dart';

class RecepcionRegistrada {
  const RecepcionRegistrada({
    required this.codigoRemision,
    required this.etiquetas,
    this.observacion = '',
    this.syncedAt,
  });

  final String codigoRemision;
  final List<EtiquetaRecepcion> etiquetas;
  final String observacion;

  // Fix: null = guardada local pero aún no confirmada por el API.
  final DateTime? syncedAt;
}
