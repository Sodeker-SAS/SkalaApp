import 'package:skala/core/error/app_exception.dart';
import 'package:skala/domain/entities/installable_unit.dart';
import 'package:skala/domain/entities/instalacion_lote.dart';
import 'package:skala/domain/repositories/instalacion_referencia_repository.dart';
import 'package:skala/domain/services/instalacion_lote_reglas.dart';

/// Aviso antes de confirmar: unidades que ya tienen alguno de los pasos.
class AvisoPasoRepetido {
  const AvisoPasoRepetido(this.unit, this.repeatedSteps);

  final InstallableUnit unit;
  final List<String> repeatedSteps;
}

/// Resultado del envío: cuántas unidades se enviaron y cuántas quedaron en
/// cola para cuando vuelva la red.
class ResumenInstalacionLote {
  const ResumenInstalacionLote({required this.sent, required this.queued});

  final int sent;
  final int queued;
}

/// Instalación masiva: los mismos pasos (o la instalación completa) a varias
/// unidades. Valida, avisa de pasos repetidos y envía en lotes de 100.
class InstalarUnidadesLoteUseCase {
  InstalarUnidadesLoteUseCase(this._repository);

  static const maxPorEnvio = 100;

  final InstalacionReferenciaRepository _repository;

  /// Unidades a las que alguno de [pasos] ya estaba registrado.
  List<AvisoPasoRepetido> avisos(
    List<InstallableUnit> unidades,
    List<String> pasos,
  ) => [
    for (final u in unidades)
      if (InstalacionLoteReglas.pasosYaRegistrados(u, pasos).isNotEmpty)
        AvisoPasoRepetido(
          u,
          InstalacionLoteReglas.pasosYaRegistrados(u, pasos),
        ),
  ];

  Future<ResumenInstalacionLote> call({
    required String obraCode,
    required List<InstallableUnit> unidades,
    required List<String> pasos,
  }) async {
    final code = obraCode.trim();
    if (code.isEmpty) {
      throw const ValidationException('Código de obra obligatorio');
    }
    if (!InstalacionLoteReglas.sonPasosValidos(pasos)) {
      throw const ValidationException('Hay un paso de instalación no válido');
    }
    final steps = InstalacionLoteReglas.normalizarPasos(pasos);
    if (steps.isEmpty) {
      throw const ValidationException('Elige al menos un paso');
    }
    final units = _sinRepetir(unidades);
    if (units.isEmpty) {
      throw const ValidationException('Selecciona al menos una unidad');
    }
    final noInstalables = units.where((u) => !u.canInstall).toList();
    if (noInstalables.isNotEmpty) {
      final u = noInstalables.first;
      throw ValidationException(
        u.isInstalled
            ? 'La pieza ${u.piece} de la OP ${u.productionOrder} ya está instalada'
            : 'La pieza ${u.piece} de la OP ${u.productionOrder} no está recibida en obra',
      );
    }

    var sent = 0;
    var queued = 0;
    for (var i = 0; i < units.length; i += maxPorEnvio) {
      final chunk = units.sublist(
        i,
        i + maxPorEnvio > units.length ? units.length : i + maxPorEnvio,
      );
      final resultado = await _repository.installBatch(
        InstalacionLote(obraCode: code, units: chunk, steps: steps),
      );
      if (resultado == ResultadoInstalacionLote.enviado) {
        sent += chunk.length;
      } else {
        queued += chunk.length;
      }
    }
    return ResumenInstalacionLote(sent: sent, queued: queued);
  }

  static List<InstallableUnit> _sinRepetir(List<InstallableUnit> unidades) {
    final vistas = <String>{};
    return [
      for (final u in unidades)
        if (vistas.add(u.installationKey)) u,
    ];
  }
}
