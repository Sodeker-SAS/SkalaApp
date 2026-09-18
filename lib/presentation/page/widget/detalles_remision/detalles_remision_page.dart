import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/page/firma_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalle_remision_detalles_page.dart';
import 'package:skala/presentation/page/widget/seguimiento/seguimiento_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_tab_bar_card_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/general/detalle_remision_general_page.dart';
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
    required this.esInstalador,
  });

  final Remision remision;
  final Obra obra;
  // Fix: solo el rol instalador ve RECIBIDO + botón FIRMAR en el tab Detalles.
  final bool esInstalador;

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
      esInstalador: widget.esInstalador,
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
    required this.esInstalador,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final SeguimientoController seguimientoController;
  final Remision remision;
  final Obra obra;
  final bool esInstalador;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final detalle = controller.detalleRemisionGeneral;

        if (detalle == null) {
          // Fix: spinner solo mientras busyGeneral; si terminó con error, mostrar mensaje.
          if (controller.busyGeneral) {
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
          esInstalador: esInstalador,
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
    required this.esInstalador,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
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
                                child: _TabInfo(
                                  topPadding: topPadding,
                                  controller: controller,
                                  detallesController: detallesController,
                                  seguimientoController: seguimientoController,
                                  obra: obra,
                                  remision: remision,
                                  detalleRemisionGeneral: detalleRemisionGeneral,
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
                              articleCount: detallesController
                                  .countBlankRecibido(
                                    controller.detallesRemisionDetalles ??
                                        const [],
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

class _TabInfo extends StatelessWidget {
  const _TabInfo({
    required this.topPadding,
    required this.controller,
    required this.detallesController,
    required this.seguimientoController,
    required this.obra,
    required this.remision,
    required this.detalleRemisionGeneral,
    required this.esInstalador,
  });

  final double topPadding;
  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final SeguimientoController seguimientoController;
  final Obra obra;
  final Remision remision;
  final DetalleRemisionGeneral detalleRemisionGeneral;
  final bool esInstalador;

  // Fix: mismo patrón de navegación que abrirFirma() del tab Detalles, sin
  // el paso de enviarRecepcion (propio de ese tab).
  Future<void> _abrirFirmaConductor(BuildContext context) async {
    final tipo = controller.siguienteTipoFirma;
    if (tipo == null || tipo != TipoFirmaRemision.transportadoPor) return;
    FocusManager.instance.primaryFocus?.unfocus();

    final guardado = await context.push<bool>(
      '/firma',
      extra: FirmaRouteArgs(
        tipo: tipo,
        codigoRemision: remision.codigoRemision,
        observacion: detalleRemisionGeneral.observacion,
      ),
    );
    if (!context.mounted || guardado != true) return;

    await controller.cargarFirmaLocal();
  }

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
            onFirmarTransportado: () => _abrirFirmaConductor(context),
          ),
          DetalleRemisionDetallesPage(
            controller: controller,
            detallesController: detallesController,
            codigoRemision: remision.codigoRemision,
            esInstalador: esInstalador,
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
