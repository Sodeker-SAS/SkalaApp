import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/firma_digital.dart';

class DetalleRemisionGeneral {
  final int codigoObra;
  final String ciudad;
  final String direccion;
  final String conductor;
  final String transportadora;
  final String placa;
  // Fix: API envía sello como String ("09466").
  final String selloSeguridad;
  final double valor;
  final String observacion;

  final FirmaDigital? firmaTransportado;
  final FirmaDigital? firmaRecibida;

  const DetalleRemisionGeneral._({
    required this.codigoObra,
    required this.ciudad,
    required this.direccion,
    required this.conductor,
    required this.transportadora,
    required this.placa,
    required this.selloSeguridad,
    required this.valor,
    required this.observacion,
    required this.firmaTransportado,
    required this.firmaRecibida,
  });

  factory DetalleRemisionGeneral({
    // Fix: fecha no se persistía; la UI usa remision.fechaRemision.
    int codigoObra = 0,
    String ciudad = '',
    String direccion = '',
    required String conductor,
    required String transportadora,
    required String placa,
    required String selloSeguridad,
    required double valor,
    String observacion = '',
    FirmaDigital? firmaTransportado,
    FirmaDigital? firmaRecibida,
  }) {
    return DetalleRemisionGeneral._(
      codigoObra: codigoObra,
      ciudad: normalizeDisplayText(ciudad),
      direccion: normalizeDisplayText(direccion),
      conductor: normalizeDisplayText(conductor),
      transportadora: normalizeDisplayText(transportadora),
      placa: normalizeDisplayText(placa),
      selloSeguridad: normalizeDisplayText(selloSeguridad),
      valor: valor,
      observacion: normalizeDisplayText(observacion),
      firmaTransportado: firmaTransportado,
      firmaRecibida: firmaRecibida,
    );
  }
}
