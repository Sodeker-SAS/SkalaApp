import 'package:skala/domian/entities/tipo_firma_remision.dart';

/// Orden de firmas locales: primero transportado, luego recibido.
class FirmaRemisionReglas {
  const FirmaRemisionReglas._();

  // Fix: mismo botón FIRMAR; el slot vacío siguiente define el destino.
  static TipoFirmaRemision? siguienteSlot({
    required bool tieneTransportado,
    required bool tieneRecibido,
  }) {
    if (!tieneTransportado) return TipoFirmaRemision.transportadoPor;
    if (!tieneRecibido) return TipoFirmaRemision.recibidoPor;
    return null;
  }
}
