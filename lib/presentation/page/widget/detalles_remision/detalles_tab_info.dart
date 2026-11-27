import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_general.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/domain/entities/tipo_firma_remision.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/especificacion_remision_controller.dart';
import 'package:skala/presentation/controller/piezas_remision_controller.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/page/firma_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles/detalle_remision_detalles_page.dart';
import 'package:skala/presentation/page/widget/no_conformidades/noconformidades_page.dart';
import 'package:skala/presentation/page/widget/detalles_remision/general/detalle_remision_general_page.dart';
import 'package:skala/presentation/page/widget/seguimiento/seguimiento_page.dart';

class TabInfo extends StatelessWidget {
  const TabInfo({
    super.key,
    required this.topPadding,
    required this.controller,
    required this.detallesController,
    required this.piezasController,
    required this.specificationController,
    required this.seguimientoController,
    required this.obra,
    required this.remision,
    required this.detalleRemisionGeneral,
    required this.esInstalador,
  });

  final double topPadding;
  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final PiezasRemisionController piezasController;
  final EspecificacionRemisionController specificationController;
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
    // Fix: la firma del conductor puede cambiar el estado de la remisión.
    await controller.refrescarEstado();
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
            // Fix: estado del backend si ya se leyó; si no, el de la ruta.
            estadoRemision:
                controller.estadoRemision ?? remision.estadoRemision,
            detalleRemisionGeneral: detalleRemisionGeneral,
            firmaTransportado: controller.firmaTransportado,
            firmaRecibida: controller.firmaRecibida,
            // Fix: el instalador no firma TRANSPORTADO POR; sin callback no
            // aparece el botón "Firmar" del conductor.
            onFirmarTransportado: esInstalador
                ? null
                : () => _abrirFirmaConductor(context),
          ),
          DetalleRemisionDetallesPage(
            controller: controller,
            detallesController: detallesController,
            piezasController: piezasController,
            specificationController: specificationController,
            codigoRemision: remision.codigoRemision,
            esInstalador: esInstalador,
            // Fix: estado 5 (recibido obra) bloquea RECIBIDO/observaciones.
            estadoRemision:
                controller.estadoRemision ?? remision.estadoRemision,
          ),
          SeguimientoPage(
            showHeader: false,
            seguimientoController: seguimientoController,
          ),
          // Fix: NC de esta remisión dentro del detalle (sin header propio).
          NoconformidadesScope(
            codigoRemision: remision.codigoRemision,
            showHeader: false,
          ),
        ],
      ),
    );
  }
}
