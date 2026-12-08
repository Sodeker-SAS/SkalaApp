import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skala/application/instalacion_referencia/cargar_unidades_referencia.dart';
import 'package:skala/core/error/app_exception.dart';
import 'package:skala/core/error/error_mapper.dart';
import 'package:skala/domain/entities/installable_unit.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/presentation/controller/unidades_referencia_controller.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/estado_tab_button.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/instalacion_masiva_sheet.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/instalacion_referencia_colores.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/unidad_card.dart';
import 'package:skala/presentation/page/widget/instalacion_referencia/unidades_referencia_route_args.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/connectivity_status_overlay.dart'
    show statusOverlayReservedWidth;
import 'package:skala/presentation/utils/build_context_extension.dart';

class UnidadesReferenciaPage extends StatelessWidget {
  const UnidadesReferenciaPage({
    super.key,
    required this.controller,
    required this.args,
  });

  final UnidadesReferenciaController controller;
  final UnidadesReferenciaRouteArgs args;

  static const _tabs = [
    (FiltroUnidades.porInstalar, 'Por instalar'),
    (FiltroUnidades.enProceso, 'En proceso'),
    (FiltroUnidades.instaladas, 'Instaladas'),
  ];

  // Registro individual: la pantalla /instalar de siempre.
  Future<void> _openOne(BuildContext context, InstallableUnit u) async {
    await context.push(
      '/instalar',
      extra: ListadoEstructuras(
        referencia: u.productionOrder,
        ubicacion:
            u.siteLocation ?? (u.description.isEmpty ? null : u.description),
        structureReference: u.reference,
        alto: u.height,
        ancho: u.width,
        porcentajeInstalacion: u.installationPercentage / 100,
        piece: u.piece,
        totalPieces: u.totalPieces,
        installationSteps: u.installationSteps,
        installationStatus: u.installationStatus,
      ),
    );
    await controller.load();
  }

  Future<void> _openSheet(BuildContext context) async {
    final steps = await InstalacionMasivaSheet.show(
      context,
      controller: controller,
      referenceName: args.title,
    );
    if (steps == null || !context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final message = await controller.installSelected(steps);
      messenger.showSnackBar(SnackBar(content: Text(message)));
    } on AppException catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text(ErrorMapper.toUserMessage(e))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final f = context.fontScale;
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final counts = controller.counts;
        final selected = controller.selectedKeys.length;
        return Scaffold(
          backgroundColor: AppColors.remisionBodyBackground,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(args.title, style: TextStyle(fontSize: 18 * f)),
                if (args.subtitle != null)
                  Text(
                    args.subtitle!,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 13 * f, color: Colors.white70),
                  ),
              ],
            ),
            actions: [
              if (controller.canSelectInTab)
                Padding(
                  // Deja libre la píldora de conexión/campana (esquina sup.).
                  padding: const EdgeInsets.only(
                    right: statusOverlayReservedWidth - 8,
                  ),
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.white,
                      side: const BorderSide(color: Colors.white70),
                    ),
                    onPressed: controller.toggleAll,
                    child: Text(
                      controller.allSelected
                          ? 'Quitar todas'
                          : 'Todas (${controller.selectableCount})',
                    ),
                  ),
                ),
            ],
          ),
          body: Column(
            children: [
              Container(
                color: Colors.white,
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
                child: Row(
                  children: [
                    for (final (tab, label) in _tabs) ...[
                      Expanded(
                        child: EstadoTabButton(
                          label: label,
                          count: counts[tab] ?? 0,
                          active: controller.tab == tab,
                          onTap: () => controller.selectTab(tab),
                        ),
                      ),
                      if (tab != _tabs.last.$1) const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
              Expanded(child: _body(context)),
            ],
          ),
          bottomNavigationBar: selected == 0
              ? null
              : SafeArea(
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(
                        top: BorderSide(
                          color: InstalacionReferenciaColores.border,
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            selected == 1
                                ? '1 seleccionada'
                                : '$selected seleccionadas',
                            style: TextStyle(
                              fontSize: 14 * f,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 48,
                          child: FilledButton(
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                            ),
                            onPressed: controller.sending
                                ? null
                                : () => _openSheet(context),
                            child: controller.sending
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Text('Registrar avance'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _body(BuildContext context) {
    final units = controller.units;
    if (units == null) {
      if (controller.busy) {
        return const Center(child: CircularProgressIndicator());
      }
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                controller.errorMessage ?? 'No se pudieron cargar las unidades',
                textAlign: TextAlign.center,
              ),
            ),
            TextButton(
              onPressed: controller.load,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }
    final visible = controller.visibleUnits;
    // El mayor de los dos: /piezas solo trae las remitidas.
    final missing = controller.notReceived > args.notReceived
        ? controller.notReceived
        : args.notReceived;
    return RefreshIndicator(
      onRefresh: controller.load,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 24),
        children: [
          if (missing > 0) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: InstalacionReferenciaColores.warningBg,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                missing == 1
                    ? '1 unidad de ${args.title} aún no se ha recibido en obra. '
                          'Aparecerá aquí cuando se reciba.'
                    : '$missing unidades de ${args.title} aún no se han '
                          'recibido en obra. Aparecerán aquí cuando se reciban.',
                style: const TextStyle(
                  fontSize: 13,
                  color: InstalacionReferenciaColores.warningFg,
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (visible.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Text(
                'No hay unidades en esta pestaña.',
                textAlign: TextAlign.center,
              ),
            )
          else
            for (final u in visible) ...[
              UnidadCard(
                unit: u,
                selected: controller.selectedKeys.contains(u.installationKey),
                onToggle: () => controller.toggle(u),
                onOpen: () => _openOne(context, u),
              ),
              const SizedBox(height: 10),
            ],
        ],
      ),
    );
  }
}
