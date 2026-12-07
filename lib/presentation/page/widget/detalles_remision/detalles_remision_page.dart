import 'package:material_ui/material_ui.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/di/especificaciones_composition.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/controller/detalles_remision_controller.dart';
import 'package:skala/presentation/controller/especificacion_remision_controller.dart';
import 'package:skala/presentation/controller/piezas_remision_controller.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/page/widget/detalles_remision/info_estructura_content.dart';

// Fix: GoRouter extra lleva Remision + Obra; DetalleRemisionGeneralPage exige Obra (no String).
class DetalleRemisionRouteArgs {
  const DetalleRemisionRouteArgs({required this.remision, required this.obra});

  factory DetalleRemisionRouteArgs.fromRemision(Remision remision) =>
      DetalleRemisionRouteArgs(
        remision: remision,
        obra: Obra(
          nombreobra: remision.nombreObra,
          fechaCreacion: DateTime.fromMillisecondsSinceEpoch(0),
          direccion: '',
          referencia: '',
          estado: '',
        ),
      );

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
  // Fix: tab Detalles lista una fila por pieza (GET /api/v1/piezas?codigo_remision=).
  late final PiezasRemisionController _piezasController =
      createPiezasRemisionController();
  // Fix: card de especificación del tab Detalles (por remisión).
  late final EspecificacionRemisionController _specificationController =
      createEspecificacionRemisionController();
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
    // Fix: estado actual del backend (la remisión de la ruta puede estar vieja).
    _controller.cargarEstado(
      codigoRemision: consecutivo,
      consecutivoObra: widget.obra.referencia,
    );
    _piezasController.loadPieces(remissionCode: consecutivo);
    _specificationController.load(remissionCode: consecutivo);
    _seguimientoController.cargarPublicaciones();
  }

  @override
  void dispose() {
    _controller.dispose();
    _detallesController.dispose();
    _piezasController.dispose();
    _specificationController.dispose();
    _seguimientoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InfoEstructuraPage(
      controller: _controller,
      detallesController: _detallesController,
      piezasController: _piezasController,
      specificationController: _specificationController,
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
    required this.piezasController,
    required this.specificationController,
    required this.seguimientoController,
    required this.remision,
    required this.obra,
    required this.esInstalador,
  });

  final InfoEstucturaController controller;
  final DetallesRemisionDetallesController detallesController;
  final PiezasRemisionController piezasController;
  final EspecificacionRemisionController specificationController;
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

        return InfoEstructuraContent(
          controller: controller,
          detallesController: detallesController,
          piezasController: piezasController,
          specificationController: specificationController,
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
