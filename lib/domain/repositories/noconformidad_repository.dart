import 'package:skala/domain/entities/noconformidad/noconformidad.dart';

// Refactor: NC se registra desde detalles de remisión (escaneo por OP).
abstract class NoconformidadRepository {
  Future<List<Noconformidad>> fetchAll();

  // Fix: resolve OP escaneada → Noconformidad para agregarla a la lista.
  Future<Noconformidad?> obtenerPorOp(String op);

  // Fix: persistir NC registrada (local); requerido por GuardarNoconformidadUseCase.
  Future<void> guardar(Noconformidad item);
}
