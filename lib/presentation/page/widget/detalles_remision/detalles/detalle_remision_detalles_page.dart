import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/entities/tipo_firma_remision.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/page/firma_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_boton_firma_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_botones_recibido_masivo_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_catidad_recibido_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_observaciones_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';

class DetalleRemisionDetallesPage extends StatelessWidget {
  const DetalleRemisionDetallesPage({
    super.key,
    required this.controller,
    required this.detallesController,
    required this.codigoRemision,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  // Fix: id de remisión para el POST /remision/{codigoRemision}/firmas.
  final String codigoRemision;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, detallesController]),
      builder: (context, _) {
        final detalles = controller.detallesRemisionDetalles;
        final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

        if (detalles == null) {
          return const Center(child: CircularProgressIndicator());
        }

        // Fix: hidratar local primero (lock); si no, GET. Tras el frame.
        if (!detallesController.isHydrated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            detallesController.hydrate(
              codigoRemision: codigoRemision,
              detalles: detalles,
              observacionEncabezado:
                  controller.detalleRemisionGeneral?.observacion,
              hasTransportadorFirma: controller.firmaTransportado != null,
            );
          });
        }

        // Fix: firma/observaciones con lista completa; la UI solo muestra filtrados.
        final filtered = detallesController.articulosFiltrados(detalles);
        final mostrarFirma = detallesController.activarFirma(detalles);
        final siguienteTipo = controller.siguienteTipoFirma;
        // Fix: mismo botón; se oculta cuando ya hay transportado y recibido.
        final mostrarBotonFlotante =
            mostrarFirma && siguienteTipo != null && keyboardInset == 0;
        const reservaBotonFlotante = 71.0;

        // Fix: 1.ª vez → TRANSPORTADO POR; 2.ª → RECIBIDO POR.
        // Fix: FIRMAR solo navega; recepción (cantidades) tras guardar la 1.ª firma.
        Future<void> abrirFirma() async {
          final tipo = controller.siguienteTipoFirma;
          if (tipo == null || detallesController.busy) return;
          FocusManager.instance.primaryFocus?.unfocus();

          final guardado = await context.push<bool>(
            '/firma',
            extra: FirmaRouteArgs(tipo: tipo, codigoRemision: codigoRemision),
          );
          if (!context.mounted) return;
          if (guardado != true) return;

          await controller.cargarFirmaLocal();

          // Fix: cantidades RECIBIDO con la 1.ª firma (transportado), no con la 2.ª.
          if (tipo != TipoFirmaRemision.transportadoPor) return;

          final detallesActuales = controller.detallesRemisionDetalles;
          if (detallesActuales == null) return;

          final enviado = await detallesController.enviarRecepcion(
            codigoRemision: codigoRemision,
            detalles: detallesActuales,
          );
          if (!context.mounted) return;
          if (!enviado) {
            final error = detallesController.errorMessage;
            if (error != null) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(error)));
            }
          }
        }

        return Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: EdgeInsets.only(
                bottom:
                    keyboardInset +
                    (mostrarBotonFlotante ? reservaBotonFlotante : 0),
              ),
              // Fix: buscador vive en DetallesTabBarCardPage; aquí solo scrollea la lista.
              child: CustomScrollView(
                slivers: _contenidoSlivers(
                  allDetalles: detalles,
                  filteredDetalles: filtered,
                ),
              ),
            ),
            if (mostrarBotonFlotante)
              Positioned(
                left: 16,
                right: 16,
                bottom: 16,
                child: DetallesBotonFirma(onPressed: abrirFirma),
              ),
          ],
        );
      },
    );
  }

  Widget _botonesRecibidoMasivo(List<DetallesRemisionDetalles> allDetalles) {
    return DetallesBotonesRecibidoMasivoPage(
      // Fix: con recepción locked no permitir limpia/rellena.
      enabled: !detallesController.recepcionLocked,
      onFillAll: () => detallesController.fillAllRecibido(allDetalles),
      onClearAll: () => detallesController.clearAllRecibido(allDetalles),
    );
  }

  List<Widget> _contenidoSlivers({
    required List<DetallesRemisionDetalles> allDetalles,
    required List<DetallesRemisionDetalles> filteredDetalles,
  }) {
    if (allDetalles.isEmpty) {
      return [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Text(
              'No hay artículos en esta remisión',
              style: TextStyle(color: AppColors.textGrey),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: DetallesObservacionesPage(
            detallesController: detallesController,
            detalles: const [],
          ),
        ),
      ];
    }

    if (filteredDetalles.isEmpty) {
      return [
        // Fix: botones visibles también con filtro vacío; actúan sobre allDetalles.
        SliverToBoxAdapter(child: _botonesRecibidoMasivo(allDetalles)),
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(
            child: Text(
              'No se encontraron artículos',
              style: TextStyle(color: AppColors.textGrey),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: DetallesObservacionesPage(
            detallesController: detallesController,
            detalles: allDetalles,
          ),
        ),
      ];
    }

    return [
      // Fix: botones al inicio de la lista con artículos (antes solo en rama isEmpty).
      SliverToBoxAdapter(child: _botonesRecibidoMasivo(allDetalles)),
      SliverPadding(
        padding: const EdgeInsets.only(left: 12, right: 12, top: 3),
        sliver: SliverList.separated(
          itemCount: filteredDetalles.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => _ArticulosLista(
            detalle: filteredDetalles[index],
            detallesController: detallesController,
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: DetallesObservacionesPage(
          detallesController: detallesController,
          detalles: allDetalles,
        ),
      ),
    ];
  }
}

class _ArticulosLista extends StatelessWidget {
  const _ArticulosLista({
    required this.detalle,
    required this.detallesController,
  });

  final DetallesRemisionDetalles detalle;
  final DetallesRemisionDetallesController detallesController;

  static const _columnaAncho = 70.0;
  static const _controlAlto = 42.0;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;

    return Material(
      elevation: 2,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: Colors.white,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 6,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: const BorderRadius.only(
                  topLeft: AppBorderRadius.radius,
                  bottomLeft: AppBorderRadius.radius,
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'OP:',
                                style: TextStyle(
                                  fontSize: 14 * fontScale,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textGrey,
                                ),
                              ),
                              Text(
                                detalle.op,
                                style: TextStyle(
                                  fontSize: 14 * fontScale,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textBlack,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            detalle.descripcion,
                            style: TextStyle(
                              fontSize: 13 * fontScale,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textBlack,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    DetallesCatidadRecibidoPage(
                      op: detalle.op,
                      cantidad: detalle.cantidad,
                      columnaAncho: _columnaAncho,
                      controlAlto: _controlAlto,
                      fontScale: fontScale,
                      detallesController: detallesController,
                    ),
                    const SizedBox(width: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
