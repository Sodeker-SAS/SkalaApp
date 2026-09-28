import 'package:skala/core/text/display_text_normalizer.dart';

/// Fix: resultado de GET /api/v1/etiqueta/{codigo} para el escáner.
class Etiqueta {
  const Etiqueta._({
    required this.codigoProducto,
    required this.pieza,
    required this.ordenProduccion,
    required this.tipoEtiqueta,
    required this.cantidad,
    required this.porcentajeInstalacion,
    required this.consecutivoEtiqueta,
    required this.consecutivoEtiquetaTotal,
    required this.estado,
    required this.consecutivoRadicado,
    required this.nombreObra,
    required this.consecutivoRemision,
    this.cantidadRecibida,
    this.faltante,
    this.fechaRecepcion,
  });

  final String codigoProducto;
  final int pieza;
  final String ordenProduccion;
  final String tipoEtiqueta;
  final int cantidad;
  final double porcentajeInstalacion;
  final int consecutivoEtiqueta;
  final int consecutivoEtiquetaTotal;
  final int estado;
  final String consecutivoRadicado;
  final String nombreObra;
  final String consecutivoRemision;
  final int? cantidadRecibida;
  final int? faltante;
  final DateTime? fechaRecepcion;

  factory Etiqueta({
    required String codigoProducto,
    required int pieza,
    required String ordenProduccion,
    required String tipoEtiqueta,
    required int cantidad,
    required double porcentajeInstalacion,
    required int consecutivoEtiqueta,
    required int consecutivoEtiquetaTotal,
    required int estado,
    required String consecutivoRadicado,
    required String nombreObra,
    required String consecutivoRemision,
    int? cantidadRecibida,
    int? faltante,
    DateTime? fechaRecepcion,
  }) {
    return Etiqueta._(
      codigoProducto: normalizeDisplayText(codigoProducto),
      pieza: pieza,
      ordenProduccion: normalizeDisplayText(ordenProduccion),
      tipoEtiqueta: normalizeDisplayText(tipoEtiqueta),
      cantidad: cantidad,
      porcentajeInstalacion: porcentajeInstalacion,
      consecutivoEtiqueta: consecutivoEtiqueta,
      consecutivoEtiquetaTotal: consecutivoEtiquetaTotal,
      estado: estado,
      consecutivoRadicado: normalizeDisplayText(consecutivoRadicado),
      nombreObra: normalizeDisplayText(nombreObra),
      consecutivoRemision: normalizeDisplayText(consecutivoRemision),
      cantidadRecibida: cantidadRecibida,
      faltante: faltante,
      fechaRecepcion: fechaRecepcion,
    );
  }

  // Fix: fecha_recepcion puede venir aunque la cantidad sea 0; solo cuenta
  // como recibida si ya tiene cantidad registrada.
  bool get isReceived => (cantidadRecibida ?? 0) > 0;
}
