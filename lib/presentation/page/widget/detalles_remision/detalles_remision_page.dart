import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/page/seguimiento_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalle_remision_detalles_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_tab_bar_card_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/general/detalle_remision_general_page.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: GoRouter extra lleva Remision + Obra; DetalleRemisionGeneralPage exige Obra (no String).
class DetalleRemisionRouteArgs {
  const DetalleRemisionRouteArgs({required this.remision, required this.obra});

  final Remision remision;
  final Obra obra;
}

// Fix: el scope crea/dispose el controller; la page solo consume datos cargados.
class InfoEstructuraScope extends StatefulWidget {
  const InfoEstructuraScope({
    super.key,
    required this.remision,
    required this.obra,
  });

  final Remision remision;
  final Obra obra;

  @override
  State<InfoEstructuraScope> createState() => _InfoEstructuraScopeState();
}

class _InfoEstructuraScopeState extends State<InfoEstructuraScope> {
  late final InfoEstucturaController _controller =
      createInfoEstructuraController();
  // Fix: estado RECIBIDO y color del botón CANTIDAD en controller de la pestaña Detalles.
  late final DetallesRemisionDetallesController _detallesController =
      createDetallesRemisionDetallesController();
  // Fix: tab Seguimiento filtra publicaciones por el código de esta remisión.
  late final SeguimientoController _seguimientoController =
      createSeguimientoController(
        codigoRemisionContexto: widget.remision.codigoRemision,
        // Fix: si se habilita adjuntar remisiones en el tab, usa la misma obra.
        consecutivoObra: widget.obra.referencia,
      );

  @override
  void initState() {
    super.initState();
    final consecutivo = widget.remision.codigoRemision;
    // Fix: GET /api/v1/remision/{consecutivo} para GENERAL + DETALLES.
    _controller.cargarInfoEstructura(consecutivo: consecutivo);
    _controller.cargarDetallesRemisionDetalles(consecutivo: consecutivo);
    // Fix: leer firma del cache para mostrarla en GENERAL al entrar a la remisión.
    _controller.cargarFirmaLocal();
    _seguimientoController.cargarPublicaciones();
  }

  @override
  void dispose() {
    _controller.dispose();
    _detallesController.dispose();
    _seguimientoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InfoEstructuraPage(
      controller: _controller,
      detallesController: _detallesController,
      seguimientoController: _seguimientoController,
      remision: widget.remision,
      obra: widget.obra,
    );
  }
}

class InfoEstructuraPage extends StatelessWidget {
  const InfoEstructuraPage({
    super.key,
    required this.controller,
    required this.detallesController,
    required this.seguimientoController,
    required this.remision,
    required this.obra,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final SeguimientoController seguimientoController;
  final Remision remision;
  final Obra obra;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final detalle = controller.detalleRemisionGeneral;

        if (detalle == null) {
          // Fix: spinner solo mientras busy; si terminó con error, mostrar mensaje.
          if (controller.busy) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  controller.errorMessage ??
                      'No se pudo cargar el detalle de la remisión',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        return _InfoEstructuraContent(
          controller: controller,
          detallesController: detallesController,
          seguimientoController: seguimientoController,
          remision: remision,
          obra: obra,
          detalleRemisionGeneral: detalle,
        );
      },
    );
  }
}

class _InfoEstructuraContent extends StatelessWidget {
  const _InfoEstructuraContent({
    required this.controller,
    required this.detallesController,
    required this.seguimientoController,
    required this.remision,
    required this.obra,
    required this.detalleRemisionGeneral,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final SeguimientoController seguimientoController;
  final Remision remision;
  final Obra obra;
  final DetalleRemisionGeneral detalleRemisionGeneral;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
      ),
      child: DefaultTabController(
        length: 3,
        child: DismissKeyboardOnTabChange(
          child: Scaffold(
            backgroundColor: remisionBodyBackground,
            body: Builder(
              builder: (context) {
                final tabController = DefaultTabController.of(context);
                return ListenableBuilder(
                  listenable: Listenable.merge([
                    tabController,
                    controller,
                    detallesController,
                  ]),
                  builder: (context, _) {
                    final topPadding =
                        tabController.index == detallesTabDetallesIndex
                        ? detallesTabBarWithSearchTopPadding
                        : detallesTabBarOnlyTopPadding;

                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Column(
                          children: [
                            RemisionHeader(
                              height: headerTotal,
                              backgroundAsset: 'assets/icons/oficina.png',
                              backgroundImageHeight: 160,
                              onBack: () => context.pop(),
                              title: 'REMISIÓN DE DESPACHO',
                              subtitle: 'Nº ${remision.codigoRemision}',
                              compactTypography: true,
                            ),
                            Expanded(
                              child: _TabInfo(
                                topPadding: topPadding,
                                controller: controller,
                                detallesController: detallesController,
                                seguimientoController: seguimientoController,
                                obra: obra,
                                remision: remision,
                                detalleRemisionGeneral: detalleRemisionGeneral,
                              ),
                            ),
                          ],
                        ),
                        /**Positioned(
                          top: MediaQuery.paddingOf(context).top + 16,
                          right: 12,
                          child: IconButton(
                            tooltip: 'No conformidades',
                            onPressed: () {
                              context.push(
                                '/noconformidades',
                                extra: {
                                  'obra': obra,
                                  'codigoRemision': remision.codigoRemision,
                                },
                              );
                            },
                            icon: Icon(
                              Icons.report_problem_outlined,
                              color: AppColors.textWhite,
                            ),
                          ),
                        ),*/
                      ],
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _TabInfo extends StatelessWidget {
  const _TabInfo({
    required this.topPadding,
    required this.controller,
    required this.detallesController,
    required this.seguimientoController,
    required this.obra,
    required this.remision,
    required this.detalleRemisionGeneral,
  });

  final double topPadding;
  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final SeguimientoController seguimientoController;
  final Obra obra;
  final Remision remision;
  final DetalleRemisionGeneral detalleRemisionGeneral;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(top: topPadding),
      child: TabBarView(
        children: [
          DetalleRemisionGeneralPage(
            obra: obra,
            remision: remision,
            detalleRemisionGeneral: detalleRemisionGeneral,
            firmaTransportado: controller.firmaTransportado,
            firmaRecibida: controller.firmaRecibida,
          ),
          DetalleRemisionDetallesPage(
            controller: controller,
            detallesController: detallesController,
          ),
          SeguimientoPage(
            showHeader: false,
            seguimientoController: seguimientoController,
          ),
        ],
      ),
    );
  }
}
