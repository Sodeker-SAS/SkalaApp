import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/domain/services/firma_remision_reglas.dart';

// Refactor: el controller consume la regla de orden de firmas vía use case,
// sin importar domain/services directamente.
class ObtenerSiguienteFirmaUseCase {
  const ObtenerSiguienteFirmaUseCase();

  TipoFirmaRemision? call({
    required bool hasTransportado,
    required bool hasRecibido,
  }) {
    return FirmaRemisionReglas.siguienteSlot(
      tieneTransportado: hasTransportado,
      tieneRecibido: hasRecibido,
    );
  }
}
