import 'package:skala/domain/entities/estado_remision.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';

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

  // Fix: con firma RECIBIDO POR o remisión en estado 5 (recibido obra) ya no
  // se edita RECIBIDO/observaciones ni se muestra FIRMAR.
  static bool recepcionCerrada({
    required bool tieneRecibido,
    required int estadoRemision,
  }) {
    return tieneRecibido || estadoRemision == EstadoRemision.recibidoobra.code;
  }
}
