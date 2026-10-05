import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';

abstract class NovedadInstalacionRepository {
  // Fix: el backend filtra por codigo_remision; antes era una petición por OP
  // (≈70 en una obra) y el backend respondía 429.
  Future<List<NovedadInstalacion>> fetchByRemision(String remisionCode);

  // Fix: solo cache SQLite; para las remisiones que no se alcanzaron a
  // consultar cuando el backend cortó por 429.
  Future<List<NovedadInstalacion>> fetchCachedByRemision(String remisionCode);

  // Fix: mismo modelo de adjunto que seguimientos (se muestra por url).
  Future<List<SeguimientoAdjunto>> fetchAttachments(int novedadCode);
}
