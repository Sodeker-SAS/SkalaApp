import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/presentation/controller/recibir_etiqueta_controller.dart';
import 'package:skala/presentation/page/widget/recibir_etiqueta/recepcion_info_card.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/recibido_estado_color_utils.dart';
import 'package:skala/presentation/utils/remision_from_etiqueta.dart';
import 'package:skala/presentation/widgets/remision_header.dart';
import 'package:skala/presentation/widgets/send_error_alert.dart';

// Fix: pantalla intermedia post-escaneo (opción "Recibir"): mismo lenguaje
// visual del detalle de remisión (RemisionHeader + tarjetas), pero con
// cantidad + recibido + Guardar; al guardar abre el detalle de la remisión.
// Fix: GoRouter extra lleva la etiqueta escaneada + su pieza de /api/v1/piezas.
class RecibirEtiquetaRouteArgs {
  const RecibirEtiquetaRouteArgs({required this.etiqueta, required this.piece});

  final Etiqueta etiqueta;
  final PiezaObra piece;
}

class RecibirEtiquetaScope extends StatefulWidget {
  const RecibirEtiquetaScope({
    super.key,
    required this.etiqueta,
    required this.piece,
  });

  final Etiqueta etiqueta;
  final PiezaObra piece;

  @override
  State<RecibirEtiquetaScope> createState() => _RecibirEtiquetaScopeState();
}

class _RecibirEtiquetaScopeState extends State<RecibirEtiquetaScope> {
  late final RecibirEtiquetaController _controller =
      createRecibirEtiquetaController(widget.etiqueta, widget.piece);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RecibirEtiquetaPage(controller: _controller);
  }
}

class RecibirEtiquetaPage extends StatelessWidget {
  const RecibirEtiquetaPage({super.key, required this.controller});

  final RecibirEtiquetaController controller;

  Future<void> _guardar(BuildContext context) async {
    FocusManager.instance.primaryFocus?.unfocus();
    final ok = await controller.guardar();
    if (!context.mounted) return;
    if (ok) {
      // Fix: recibir no implica instalar (puede tardar días); al guardar se
      // abre el detalle de la remisión de la etiqueta.
      context.pushReplacement(
        '/info_estructura',
        extra: remisionFromEtiqueta(controller.etiqueta),
      );
      return;
    }
    final error = controller.errorMessage;
    if (error != null) {
      // Fix: alerta (no SnackBar) para que se vea qué campo pidió el backend.
      await SendErrorAlert.show(context, message: error);
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    final etiqueta = controller.etiqueta;
    final piece = controller.piece;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        // Fix: en iOS describe el fondo; dark → hora/batería en blanco.
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: remisionBodyBackground,
        body: Column(
          children: [
            RemisionHeader(
              height: headerTotal,
              onBack: () => context.pop(),
              title: etiqueta.ordenProduccion.toUpperCase(),
              // Fix: remisión de la pieza debajo de la OP; la obra queda en la tarjeta.
              subtitle: etiqueta.consecutivoRemision.isNotEmpty
                  ? 'REMISIÓN N. ${etiqueta.consecutivoRemision}'
                  : etiqueta.nombreObra.toUpperCase(),
              compactTypography: true,
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(top: 10, bottom: 20),
                    child: Column(
                      children: [
                        RecepcionInfoCard(
                          icon: Icons.inventory_2_outlined,
                          title: 'INFORMACIÓN DEL PRODUCTO',
                          rows: [
                            RecepcionInfoRow(
                              icon: Icons.numbers,
                              text: 'ORDEN DE PRODUCCIÓN',
                              value: etiqueta.ordenProduccion,
                            ),
                            // Fix: remisión a la que pertenece la pieza escaneada.
                            RecepcionInfoRow(
                              icon: Icons.receipt_long_outlined,
                              text: 'REMISIÓN',
                              value: etiqueta.consecutivoRemision.isNotEmpty
                                  ? etiqueta.consecutivoRemision
                                  : 'SIN REMISIÓN',
                            ),
                            RecepcionInfoRow(
                              icon: Icons.location_city,
                              text: 'OBRA',
                              value: etiqueta.nombreObra,
                            ),
                            // Fix: pieza / total_piezas (ej. 1/3) y descripción de /piezas.
                            RecepcionInfoRow(
                              icon: Icons.widgets_outlined,
                              text: 'PIEZA',
                              value: '${piece.piece}/${piece.totalPieces}',
                            ),
                            RecepcionInfoRow(
                              icon: Icons.description_outlined,
                              text: 'DESCRIPCIÓN',
                              value: piece.description,
                            ),
                          ],
                        ),
                        RecepcionInfoCard(
                          icon: Icons.move_to_inbox_outlined,
                          title: 'RECEPCIÓN',
                          children: [
                            CantidadRecibidoRow(
                              cantidad: etiqueta.cantidad,
                              recibidoController: controller.recibidoController,
                              cantidadColor: RecibidoEstadoColorUtils.colorDe(
                                controller.recibidoEstado,
                              ),
                            ),
                            if (controller.errorMessage != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                controller.errorMessage!,
                                style: TextStyle(color: AppColors.danger),
                              ),
                            ],
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.textWhite,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: AppBorderRadius.circular,
                                  ),
                                ),
                                onPressed: controller.busy
                                    ? null
                                    : () => _guardar(context),
                                child: controller.busy
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Guardar'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
