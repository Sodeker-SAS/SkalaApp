import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';

abstract class FirmaRepository {
  // Fix: guardar/leer por tipo para los dos campos de la remisión.
  Future<void> guardarFirma(FirmaDigital firma, TipoFirmaRemision tipo);

  Future<FirmaDigital?> obtenerFirma(TipoFirmaRemision tipo);

  Future<void> enviarFirmaRemision({
    required String codigoRemision,
    required FirmaDigital firma,
    required TipoFirmaRemision tipo,
  });
}
