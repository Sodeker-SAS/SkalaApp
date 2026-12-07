import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/especificacion_remision_controller.dart';
import 'package:skala/presentation/controller/piezas_remision_controller.dart';
import 'package:skala/presentation/page/firma_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_boton_firma_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_botones_recibido_masivo_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_especificacion_card.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_observaciones_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalles_pieza_card.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/send_error_alert.dart';

// Fix: banderas temporales para esconder UI de Detalles a pedido; cambiar a
// true para restaurarlas.
const _mostrarBotonesRecibidoMasivo = false;

class DetalleRemisionDetallesPage extends StatelessWidget {
  const DetalleRemisionDetallesPage({
    super.key,
    required this.controller,
    required this.detallesController,
    required this.piezasController,
    required this.specificationController,
    required this.codigoRemision,
    required this.esInstalador,
    required this.estadoRemision,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  // Fix: piezas por OP de GET /api/v1/piezas?codigo_remision=.
  final PiezasRemisionController piezasController;
  // Fix: especificación de la remisión (fake o endpoint según el composition).
  final EspecificacionRemisionController specificationController;
  // Fix: id de remisión para el POST /remision/{codigoRemision}/firmas.
  final String codigoRemision;
  // Fix: RECIBIDO + botón FIRMAR solo visibles para el rol instalador.
  final bool esInstalador;
  // Fix: estado actual de la remisión (backend o ruta).
  final int estadoRemision;

  // Fix: firmada o en estado 5 → campos bloqueados en gris y sin FIRMAR.
  bool get _recepcionCerrada =>
      controller.isReceptionClosed(remisionStatus: estadoRemision);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        controller,
        detallesController,
        piezasController,
        specificationController,
      ]),
      builder: (context, _) {
        // Fix: RECIBIDO, firma y envío van por pieza (filas de /api/v1/piezas).
        final pieces = piezasController.pieces;
        final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;

        if (pieces == null) {
          return piezasController.busy
              ? const Center(child: CircularProgressIndicator())
              : _mensaje(
                  piezasController.errorMessage ??
                      'No se pudieron cargar las piezas',
                  onRetry: piezasController.reload,
                );
        }

        // Fix: hidratar local primero (lock); si no, estado de /piezas. Tras el frame.
        if (!detallesController.isHydrated) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            detallesController.hydrate(
              codigoRemision: codigoRemision,
              pieces: pieces,
              // Fix: observación del instalador, no la general de la remisión
              // (si no, al firmar la reenviaba como observacion_recibe_obra).
              observacionEncabezado:
                  controller.detalleRemisionGeneral?.observacionRecibeObra,
              hasRecibidoFirma: controller.firmaRecibida != null,
            );
          });
        }

        // Fix: firma/observaciones con lista completa; la UI solo muestra
        // filtrados (búsqueda del mismo campo del tab).
        final filteredPieces = piezasController.filterPieces(
          detallesController.searchController.text,
        );
        final mostrarFirma = detallesController.activarFirma(pieces);
        // Fix: instalador solo firma RECIBIDO POR (firma_recibe_obra); nunca transportado.
        TipoFirmaRemision? tipoFirmaBoton() {
          if (_recepcionCerrada) return null;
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

        // Fix: FIRMAR solo navega; recepción por pieza (estado_recibe_obra) tras
        // guardar la firma RECIBIDO POR del instalador.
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

          await detallesController.enviarRecepcion(
            codigoRemision: codigoRemision,
            pieces: pieces,
          );
          // Fix: la recepción cambia el estado de la remisión en el backend.
          await controller.refrescarEstado();
          if (!context.mounted) return;
          // Fix: también avisa si la recepción quedó guardada pero la NC no.
          final error = detallesController.errorMessage;
          if (error != null) {
            // Fix: alerta (no SnackBar) para que se vea qué campo pidió el backend.
            await SendErrorAlert.show(context, message: error);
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
                  allPieces: pieces,
                  filteredPieces: filteredPieces,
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

  Widget _botonesRecibidoMasivo(List<PiezaObra> allPieces) {
    return DetallesBotonesRecibidoMasivoPage(
      // Fix: con recepción locked no permitir limpia/rellena.
      enabled: !detallesController.recepcionLocked && !_recepcionCerrada,
      onFillAll: () => detallesController.fillAllRecibido(allPieces),
      onClearAll: () => detallesController.clearAllRecibido(allPieces),
    );
  }

  // Fix: card de especificación con el mismo margen que la lista de
  // artículos: 12 a los lados, 3 arriba y 10 de separación abajo; sin datos
  // aún → no ocupa espacio.
  Widget _especificacionCard() {
    final specification = specificationController.specification;
    if (specification == null) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(12, 3, 12, 10),
      sliver: SliverToBoxAdapter(
        child: DetallesEspecificacionCard(
          specification: specification,
          detallesController: detallesController,
          esInstalador: esInstalador,
          locked: _recepcionCerrada,
        ),
      ),
    );
  }

  List<Widget> _contenidoSlivers({
    required List<PiezaObra> allPieces,
    required List<PiezaObra> filteredPieces,
  }) {
    final observaciones = esInstalador
        ? SliverToBoxAdapter(
            child: DetallesObservacionesPage(
              detallesController: detallesController,
              pieces: allPieces,
              isSigned: _recepcionCerrada,
            ),
          )
        : null;

    if (filteredPieces.isEmpty) {
      return [
        // Fix: botones visibles también con filtro vacío; actúan sobre allPieces.
        if (_mostrarBotonesRecibidoMasivo && allPieces.isNotEmpty)
          SliverToBoxAdapter(child: _botonesRecibidoMasivo(allPieces)),
        // Fix: card de especificación visible aunque la búsqueda no encuentre piezas.
        _especificacionCard(),
        SliverFillRemaining(
          hasScrollBody: false,
          child: _mensaje(
            allPieces.isEmpty
                ? 'No hay piezas en esta remisión'
                : 'No se encontraron piezas',
          ),
        ),
        ?observaciones,
      ];
    }

    return [
      // Fix: botones al inicio de la lista con artículos (antes solo en rama isEmpty).
      if (_mostrarBotonesRecibidoMasivo)
        SliverToBoxAdapter(child: _botonesRecibidoMasivo(allPieces)),
      // Fix: card de especificación antes del listado de artículos.
      _especificacionCard(),
      SliverPadding(
        padding: const EdgeInsets.only(left: 12, right: 12, top: 3),
        sliver: SliverList.separated(
          itemCount: filteredPieces.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) => DetallesPiezaCard(
            piece: filteredPieces[index],
            detallesController: detallesController,
            esInstalador: esInstalador,
            locked: _recepcionCerrada,
          ),
        ),
      ),
      ?observaciones,
    ];
  }

  Widget _mensaje(String text, {Future<void> Function()? onRetry}) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.textGrey),
          ),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Reintentar')),
        ],
      ),
    );
  }
}
