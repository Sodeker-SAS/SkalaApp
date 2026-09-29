import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/seleccionar_op_noconformidad_ops_list.dart';

// Fix: modal NC en 1 paso — OPs de la remisión del tab o, en la obra, de
// todas sus remisiones (ya no se elige remisión primero).
Future<DetallesRemisionDetalles?> showSeleccionarOpNoconformidadSheet(
  BuildContext context, {
  required NoconformidadesController controller,
}) {
  return showModalBottomSheet<DetallesRemisionDetalles>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => SeleccionarOpNoconformidadSheet(controller: controller),
  );
}

class SeleccionarOpNoconformidadSheet extends StatefulWidget {
  const SeleccionarOpNoconformidadSheet({super.key, required this.controller});

  final NoconformidadesController controller;

  @override
  State<SeleccionarOpNoconformidadSheet> createState() =>
      _SeleccionarOpNoconformidadSheetState();
}

class _SeleccionarOpNoconformidadSheetState
    extends State<SeleccionarOpNoconformidadSheet> {
  late final bool _esObra =
      widget.controller.codigoRemision?.trim().isEmpty ?? true;
  late final Future<List<DetallesRemisionDetalles>> _opsFuture = _esObra
      ? widget.controller.listarOpsDeObra()
      : widget.controller.listarOpsDeRemision(
          widget.controller.codigoRemision!.trim(),
        );

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Seleccionar OP',
                    style: TextStyle(
                      fontSize: 20 * context.fontScale,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textBlack,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _esObra
                        ? 'OPs de todas las remisiones de la obra.'
                        : 'Elige un artículo para la no conformidad.',
                    style: TextStyle(
                      fontSize: 13 * context.fontScale,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: SeleccionarOpNoconformidadOpsList(
                // Fix: lista OPs + buscador en widget propio; sheet solo orquesta.
                future: _opsFuture,
                errorMessage: widget.controller.errorMessage,
                // Fix: en la obra muestra la remisión de cada OP.
                remisionDe: _esObra ? widget.controller.remisionDeOp : null,
                onSelect: (item) => Navigator.of(context).pop(item),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
