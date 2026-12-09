import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/services/instalacion_lote_reglas.dart';
import 'package:skala/presentation/controller/unidades_referencia_controller.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/instalacion_referencia_colores.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/estado_tab_button.dart'
    show unidades;
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';

/// Hoja de instalación masiva: «Instalación completa» o pasos sueltos para
/// todas las seleccionadas. Devuelve los códigos elegidos o null si se cancela.
class InstalacionMasivaSheet extends StatefulWidget {
  const InstalacionMasivaSheet({
    super.key,
    required this.controller,
    required this.referenceName,
  });

  final UnidadesReferenciaController controller;
  final String referenceName;

  static Future<List<String>?> show(
    BuildContext context, {
    required UnidadesReferenciaController controller,
    required String referenceName,
  }) => showModalBottomSheet<List<String>>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    backgroundColor: Colors.white,
    builder: (_) => InstalacionMasivaSheet(
      controller: controller,
      referenceName: referenceName,
    ),
  );

  @override
  State<InstalacionMasivaSheet> createState() => _InstalacionMasivaSheetState();
}

class _InstalacionMasivaSheetState extends State<InstalacionMasivaSheet> {
  static const _names = [
    'Anclaje',
    'Aluminio',
    'Vidrio',
    'Sellos',
    'Finalizado',
  ];
  final _codes = InstalacionLoteReglas.pasosCompletos;
  final Set<String> _chosen = {};

  bool get _all => _chosen.length == _codes.length;

  @override
  Widget build(BuildContext context) {
    final f = context.fontScale;
    final units = widget.controller.selectedUnits;
    final steps = InstalacionLoteReglas.normalizarPasos(_chosen);
    final overlap = steps.isEmpty
        ? 0
        : widget.controller.warnings(steps).length;
    final names = units
        .take(3)
        .map((u) => u.siteLocation ?? 'OP ${u.productionOrder}-P${u.piece}')
        .join(', ');
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFCFD3DD),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Registrar avance en ${unidades(units.length)}',
              style: TextStyle(fontSize: 18 * f, fontWeight: FontWeight.w500),
            ),
            Text(
              '${widget.referenceName} · $names'
              '${units.length > 3 ? ' y ${units.length - 3} más' : ''}',
              style: TextStyle(
                fontSize: 13 * f,
                color: InstalacionReferenciaColores.muted,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 48,
              child: _all
                  ? FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: InstalacionReferenciaColores.installed,
                      ),
                      onPressed: () => setState(_chosen.clear),
                      child: const Text('Instalación completa (5 pasos)'),
                    )
                  : OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: InstalacionReferenciaColores.installed,
                        side: const BorderSide(
                          color: InstalacionReferenciaColores.done,
                        ),
                      ),
                      onPressed: () => setState(() => _chosen.addAll(_codes)),
                      child: const Text('Instalación completa (5 pasos)'),
                    ),
            ),
            const SizedBox(height: 12),
            Text(
              'O elige los pasos terminados en todas:',
              style: TextStyle(
                fontSize: 13 * f,
                color: InstalacionReferenciaColores.muted,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _codes.length; i++)
                  FilterChip(
                    label: Text(_names[i]),
                    backgroundColor: Colors.white,
                    selected: _chosen.contains(_codes[i]),
                    selectedColor: AppColors.primary,
                    checkmarkColor: Colors.white,
                    labelStyle: TextStyle(
                      color: _chosen.contains(_codes[i])
                          ? Colors.white
                          : InstalacionReferenciaColores.body,
                    ),
                    onSelected: (on) => setState(
                      () => on
                          ? _chosen.add(_codes[i])
                          : _chosen.remove(_codes[i]),
                    ),
                  ),
              ],
            ),
            if (overlap > 0) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: InstalacionReferenciaColores.infoBg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$overlap de ${unidades(units.length)} ya '
                  '${overlap == 1 ? 'tiene' : 'tienen'} alguno de estos pasos. '
                  'Se conservan y solo se suman los que faltan.',
                  style: TextStyle(
                    fontSize: 13 * f,
                    color: InstalacionReferenciaColores.infoFg,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  height: 48,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: InstalacionReferenciaColores.body,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Cancelar'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SizedBox(
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: steps.isEmpty
                          ? null
                          : () => Navigator.of(context).pop(steps),
                      child: Text(
                        steps.isEmpty
                            ? 'Elige al menos un paso'
                            : 'Registrar en ${unidades(units.length)}',
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
