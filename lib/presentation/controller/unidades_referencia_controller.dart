import 'package:flutter/widgets.dart';
import 'package:skala/application/instalacion_referencia/cargar_unidades_referencia.dart';
import 'package:skala/application/instalacion_referencia/instalar_unidades_lote.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/core/logging/app_logger.dart';
import 'package:skala/domain/entities/installable_unit.dart';

/// Unidades de una referencia: pestañas por estado, selección múltiple e
/// instalación masiva.
class UnidadesReferenciaController extends ChangeNotifier {
  UnidadesReferenciaController(
    this._load,
    this._install, {
    required this.obraCode,
    required this.contractItemId,
    String? preselectedKey,
  }) : _preselectedKey = preselectedKey;

  final CargarUnidadesReferenciaUseCase _load;
  final InstalarUnidadesLoteUseCase _install;
  final String obraCode;
  final int? contractItemId;
  String? _preselectedKey;

  List<InstallableUnit>? units;
  FiltroUnidades tab = FiltroUnidades.porInstalar;
  final Set<String> selectedKeys = {};
  bool busy = false;
  bool sending = false;
  String? errorMessage;

  Map<FiltroUnidades, int> get counts =>
      CargarUnidadesReferenciaUseCase.conteos(units ?? const []);

  List<InstallableUnit> get visibleUnits =>
      CargarUnidadesReferenciaUseCase.filtrar(units ?? const [], tab);

  int get notReceived => counts[FiltroUnidades.noRecibidas] ?? 0;

  List<InstallableUnit> get selectedUnits => [
    for (final u in units ?? const <InstallableUnit>[])
      if (selectedKeys.contains(u.installationKey)) u,
  ];

  List<InstallableUnit> get _selectableVisible =>
      visibleUnits.where((u) => u.canInstall).toList(growable: false);

  bool get canSelectInTab => _selectableVisible.isNotEmpty;

  bool get allSelected =>
      canSelectInTab &&
      _selectableVisible.every((u) => selectedKeys.contains(u.installationKey));

  int get selectableCount => _selectableVisible.length;

  void selectTab(FiltroUnidades value) {
    tab = value;
    notifyListeners();
  }

  void toggle(InstallableUnit unit) {
    if (!unit.canInstall) return;
    if (!selectedKeys.remove(unit.installationKey)) {
      selectedKeys.add(unit.installationKey);
    }
    notifyListeners();
  }

  void toggleAll() {
    if (allSelected) {
      selectedKeys.clear();
    } else {
      selectedKeys.addAll(_selectableVisible.map((u) => u.installationKey));
    }
    notifyListeners();
  }

  void clearSelection() {
    selectedKeys.clear();
    notifyListeners();
  }

  List<AvisoPasoRepetido> warnings(List<String> steps) =>
      _install.avisos(selectedUnits, steps);

  Future<void> load() async {
    busy = true;
    errorMessage = null;
    notifyListeners();
    try {
      units = await _load(obraCode: obraCode, contractItemId: contractItemId);
      // Se quitan de la selección las que ya no se pueden instalar.
      final installable = {
        for (final u in units!)
          if (u.canInstall) u.installationKey,
      };
      selectedKeys.retainWhere(installable.contains);
      _applyPreselection();
    } on AppException catch (e, st) {
      _logError('Error cargando unidades', e, st);
      errorMessage = ErrorMapper.toUserMessage(e);
    } catch (e, st) {
      _logError('Error inesperado cargando unidades', e, st);
      errorMessage = ErrorMapper.fromObject(e);
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  /// Envía los pasos a las seleccionadas. Devuelve el mensaje para el
  /// instalador; lanza AppException si se rechaza.
  Future<String> installSelected(List<String> steps) async {
    sending = true;
    notifyListeners();
    try {
      final resumen = await _install(
        obraCode: obraCode,
        unidades: selectedUnits,
        pasos: steps,
      );
      selectedKeys.clear();
      await load();
      String n(int c) => c == 1 ? '1 unidad' : '$c unidades';
      return resumen.queued == 0
          ? '${n(resumen.sent)} con avance registrado.'
          : '${n(resumen.queued)} guardadas en el teléfono; '
                'se envían al tener conexión.';
    } finally {
      sending = false;
      notifyListeners();
    }
  }

  // QR: la unidad escaneada llega seleccionada y en su pestaña.
  void _applyPreselection() {
    final key = _preselectedKey;
    if (key == null) return;
    _preselectedKey = null;
    for (final u in units ?? const <InstallableUnit>[]) {
      if (u.installationKey != key) continue;
      tab = u.isInstalled
          ? FiltroUnidades.instaladas
          : u.isInProgress
          ? FiltroUnidades.enProceso
          : FiltroUnidades.porInstalar;
      if (u.canInstall) selectedKeys.add(key);
    }
  }

  void _logError(String message, Object error, StackTrace stackTrace) {
    AppLogger.instance.error(
      message,
      error: error,
      stackTrace: stackTrace,
      tag: 'InstalacionReferencia',
    );
  }
}
