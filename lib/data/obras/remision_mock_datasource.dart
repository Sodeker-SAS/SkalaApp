import 'package:skala/core/text/display_text_normalizer.dart';
import 'package:skala/domain/entities/remision.dart';

class RemisionMockDatasource {
  // Fix: firma alineada al repo; mock aún ignora consecutivo_obra.
  Future<List<Remision>> fetchRemisiones({
    required String consecutivoObra,
  }) async {
    // Refactor: datos mock variados (código, fecha y estado) para probar listado y filtros.
    return [
      Remision(
        codigoRemision: '703',
        fechaRemision: DateTime.now(),
        estadoRemision: 1,
      ),
      Remision(
        codigoRemision: '1234567890123',
        fechaRemision: DateTime(2026, 6, 21),
        estadoRemision: 1,
      ),
      Remision(
        codigoRemision: '8901234567890',
        fechaRemision: DateTime(2026, 6, 20),
        estadoRemision: 3,
      ),
      Remision(
        codigoRemision: '9012345678901',
        fechaRemision: DateTime(2026, 6, 19),
        estadoRemision: 0,
      ),
      Remision(
        codigoRemision: '7701103710615',
        fechaRemision: DateTime(2026, 6, 18),
        estadoRemision: 1,
      ),
      Remision(
        codigoRemision: '7701103710616',
        fechaRemision: DateTime(2026, 6, 17),
        estadoRemision: 2,
      ),
      Remision(
        codigoRemision: '7701103710617',
        fechaRemision: DateTime(2026, 6, 16),
        estadoRemision: 1,
      ),
      Remision(
        codigoRemision: '7701103710618',
        fechaRemision: DateTime(2026, 6, 15),
        estadoRemision: 1,
      ),
      Remision(
        codigoRemision: '7701103710619',
        fechaRemision: DateTime(2026, 6, 14),
        estadoRemision: 3,
      ),
      Remision(
        codigoRemision: '7701103710620',
        fechaRemision: DateTime(2026, 6, 13),
        estadoRemision: 0,
      ),
      Remision(
        codigoRemision: '134556754645',
        fechaRemision: DateTime(2026, 6, 12),
        estadoRemision: 3,
      ),
      Remision(
        codigoRemision: '174535467',
        fechaRemision: DateTime(2026, 6, 11),
        estadoRemision: 3,
      ),
      Remision(
        codigoRemision: '1098764576',
        fechaRemision: DateTime(2026, 6, 10),
        estadoRemision: 0,
      ),
      Remision(
        codigoRemision: '17697665756',
        fechaRemision: DateTime(2026, 6, 9),
        estadoRemision: 0,
      ),
      Remision(
        codigoRemision: '167567567',
        fechaRemision: DateTime(2026, 6, 8),
        estadoRemision: 0,
      ),
      Remision(
        codigoRemision: '156734354657',
        fechaRemision: DateTime(2026, 6, 7),
        estadoRemision: 2,
      ),
      Remision(
        codigoRemision: '16586756',
        fechaRemision: DateTime(2026, 6, 6),
        estadoRemision: 2,
      ),
      Remision(
        codigoRemision: '156753546365',
        fechaRemision: DateTime(2026, 6, 5),
        estadoRemision: 1,
      ),
    ];
  }

  // Fix: el QR puede no coincidir con ninguna remisión; el retorno debe ser nullable.
  Future<Remision?> fetchRemisionPorCodigo(String codigo) async {
    final codigoNormalizado = normalizeDisplayText(codigo);
    // Fix: búsqueda por código en mock global (sin filtro de obra).
    final remisiones = await fetchRemisiones(consecutivoObra: '_');
    for (final remision in remisiones) {
      if (remision.codigoRemision == codigoNormalizado) return remision;
    }
    return null;
  }
}
