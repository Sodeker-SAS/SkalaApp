import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/page/firma_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_articulos_lista_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_boton_firma_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_botones_recibido_masivo_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_observaciones_page.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: banderas temporales para esconder UI de Detalles a pedido; cambiar a
// true para restaurarlas.
const _mostrarBotonesRecibidoMasivo = false;

class DetalleRemisionDetallesPage extends StatelessWidget {
  const DetalleRemisionDetallesPage({
    super.key,
    required this.controller,
    required this.detallesController,
    required this.codigoRemision,
    required this.esInstalador,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  // Fix: id de remisión para el POST /remision/{codigoRemision}/firmas.
  final String codigoRemision;
  // Fix: RECIBIDO + botón FIRMAR solo visibles para el rol instalador.
  final bool esInstalador;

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
              // Fix: observación del instalador, no la general de la remisión
              // (si no, al firmar la reenviaba como observacion_recibe_obra).
              observacionEncabezado:
                  controller.detalleRemisionGeneral?.observacionRecibeObra,
              hasRecibidoFirma: controller.firmaRecibida != null,
            );
          });
        }

        // Fix: firma/observaciones con lista completa; la UI solo muestra filtrados.
        final filtered = detallesController.articulosFiltrados(detalles);
        final mostrarFirma = detallesController.activarFirma(detalles);
        // Fix: instalador solo firma RECIBIDO POR (firma_recibe_obra); nunca transportado.
        TipoFirmaRemision? tipoFirmaBoton() {
          if (esInstalador) {
            return controller.firmaRecibida == null
                ? TipoFirmaRemision.recibidoPor
                : null;
          }
          return controller.siguienteTipoFirma;
        }

        final siguienteTipo = tipoFirmaBoton();
        // Fix: mismo botón; se oculta cuando ya hay transportado y recibido.
        final mostrarBotonFlotante =
            mostrarFirma && siguienteTipo != null && keyboardInset == 0;
        const reservaBotonFlotante = 71.0;

        // Fix: FIRMAR solo navega; recepción (cantidades) tras guardar la
        // firma RECIBIDO POR del instalador.
        Future<void> abrirFirma() async {
          final tipo = tipoFirmaBoton();
          if (tipo == null || detallesController.busy) return;
          FocusManager.instance.primaryFocus?.unfocus();

          final guardado = await context.push<bool>(
            '/firma',
            extra: FirmaRouteArgs(
              tipo: tipo,
              codigoRemision: codigoRemision,
              // Fix: observación del instalador viaja con firma_recibe_obra (POST /firmas).
              observacion: detallesController.observaciones,
            ),
          );
          if (!context.mounted) return;
          if (guardado != true) return;

          await controller.cargarFirmaLocal();

          // Fix: RECIBIDO se envía solo con la firma del instalador (RECIBIDO
          // POR); ya no con la del conductor/transportador.
          if (tipo != TipoFirmaRemision.recibidoPor) return;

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
            if (mostrarBotonFlotante && esInstalador)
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
        if (esInstalador)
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
        if (_mostrarBotonesRecibidoMasivo)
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
        if (esInstalador)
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
      if (_mostrarBotonesRecibidoMasivo)
        SliverToBoxAdapter(child: _botonesRecibidoMasivo(allDetalles)),
      SliverPadding(
        padding: const EdgeInsets.only(left: 12, right: 12, top: 3),
        sliver: SliverList.separated(
          itemCount: filteredDetalles.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => ArticulosLista(
            detalle: filteredDetalles[index],
            detallesController: detallesController,
            esInstalador: esInstalador,
          ),
        ),
      ),
      if (esInstalador)
        SliverToBoxAdapter(
          child: DetallesObservacionesPage(
            detallesController: detallesController,
            detalles: allDetalles,
          ),
        ),
    ];
  }
}
