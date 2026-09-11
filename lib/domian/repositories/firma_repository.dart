import 'package:skala/domian/entities/firma_digital.dart';
import 'package:skala/domian/entities/firma_registrada.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';

abstract class FirmaRepository {
  Future<void> guardarFirma(FirmaDigital firma, TipoFirmaRemision tipo);
  Future<FirmaDigital?> obtenerFirma(TipoFirmaRemision tipo);

  Future<void> enviarFirmaRemision({
    required String codigoRemision,
    required FirmaDigital firma,
    required TipoFirmaRemision tipo,
  });

  // Fix: soporte para purga por antigüedad (7 días), igual que recepción/instalación.
  Future<void> marcarSincronizado(
    String codigoRemision,
    TipoFirmaRemision tipo,
  );
  Future<List<FirmaRegistrada>> listarFirmasGuardadas();
  Future<void> eliminar(String codigoRemision, TipoFirmaRemision tipo);
}
