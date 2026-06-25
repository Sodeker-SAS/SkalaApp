import 'package:skala/core/text/display_text_normalizer.dart';

class DetalleRemisionGeneral {
  final DateTime fecha;
  final int codigoObra;
  final String ciudad;
  final String direccion;
  final String conductor;
  final String transportadora;
  final String placa;
  final int selloSeguridad;
  final double valor;

  const DetalleRemisionGeneral._({
    required this.fecha,
    required this.codigoObra,
    required this.ciudad,
    required this.direccion,
    required this.conductor,
    required this.transportadora,
    required this.placa,
    required this.selloSeguridad,
    required this.valor,
  });
  factory DetalleRemisionGeneral({
    required DateTime fecha,
    required int codigoObra,
    required String ciudad,
    required String direccion,
    required String conductor,
    required String transportadora,
    required String placa,
    required int selloSeguridad,
    required double valor,
  }) {
    return DetalleRemisionGeneral._(
      fecha: fecha,
      codigoObra: codigoObra,
      ciudad: normalizeDisplayText(ciudad),
      direccion: normalizeDisplayText(direccion),
      conductor: normalizeDisplayText(conductor),
      transportadora: normalizeDisplayText(transportadora),
      placa: normalizeDisplayText(placa),
      selloSeguridad: selloSeguridad,
      valor: valor,
    );
  }
}
