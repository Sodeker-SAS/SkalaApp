import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/especificacion_remision_controller.dart';
import 'package:skala/presentation/controller/piezas_remision_controller.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_tab_info.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_tab_bar_card_page.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Refactor: auditoría 2026-09-28 (P3-11) — contenido con header + tabs de la
// remisión, extraído de detalles_remision_page.dart.
class InfoEstructuraContent extends StatelessWidget {
  const InfoEstructuraContent({
    super.key,
    required this.controller,
    required this.detallesController,
    required this.piezasController,
    required this.specificationController,
    required this.seguimientoController,
    required this.remision,
    required this.obra,
    required this.detalleRemisionGeneral,
    required this.esInstalador,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final PiezasRemisionController piezasController;
  final EspecificacionRemisionController specificationController;
  final SeguimientoController seguimientoController;
  final Remision remision;
  final Obra obra;
  final DetalleRemisionGeneral detalleRemisionGeneral;
  final bool esInstalador;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        // Fix: en iOS describe el fondo; dark → hora/batería en blanco.
        statusBarBrightness: Brightness.dark,
      ),
      child: DefaultTabController(
        // Fix: GENERAL, DETALLES, SEGUIMIENTO y NO CONFORMIDADES.
        length: 4,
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
                    piezasController,
                  ]),
                  builder: (context, _) {
                    final topPadding =
                        detallesTabHabilitado &&
                            tabController.index == detallesTabDetallesIndex
                        ? detallesTabBarWithSearchTopPadding
                        : detallesTabBarOnlyTopPadding;

                    // Fix: top ya se maneja a mano con topInset; sin SafeArea
                    // bottom, la barra de navegación de 3 botones tapaba el
                    // último artículo del tab DETALLES en algunos dispositivos.
                    return SafeArea(
                      top: false,
                      child: Stack(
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
                                child: TabInfo(
                                  topPadding: topPadding,
                                  controller: controller,
                                  detallesController: detallesController,
                                  piezasController: piezasController,
                                  specificationController:
                                      specificationController,
                                  seguimientoController: seguimientoController,
                                  obra: obra,
                                  remision: remision,
                                  detalleRemisionGeneral:
                                      detalleRemisionGeneral,
                                  esInstalador: esInstalador,
                                ),
                              ),
                            ],
                          ),
                          Positioned(
                            top: headerTotal - remisionSearchCardOverlap,
                            left: 10,
                            right: 10,
                            child: DetallesTabBarCardPage(
                              detallesController: detallesController,
                              // Fix: pendientes = piezas sin RECIBIDO.
                              articleCount: detallesController
                                  .countBlankRecibidoKeys(
                                    (piezasController.pieces ?? const [])
                                        .map((p) => p.receptionKey),
                                  ),
                            ),
                          ),
                        ],
                      ),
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
