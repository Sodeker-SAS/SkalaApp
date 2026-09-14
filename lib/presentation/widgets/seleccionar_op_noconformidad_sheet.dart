import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domain/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/seleccionar_op_noconformidad_ops_list.dart';
import 'package:skala/presentation/widgets/seleccionar_op_noconformidad_remisiones_listd.dart';

// Fix: modal NC en 2 pasos — remisiones de la obra, luego OPs de la elegida.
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
  Remision? _selectedRemision;
  late Future<List<Remision>> _remisionesFuture;
  Future<List<DetallesRemisionDetalles>>? _opsFuture;

  @override
  void initState() {
    super.initState();
    final existingCodigo = widget.controller.codigoRemision?.trim() ?? '';
    if (existingCodigo.isNotEmpty) {
      // Fix: si ya hay remisión en contexto, salta directo a OPs.
      _selectedRemision = null;
      _opsFuture = widget.controller.listarOpsDeRemision(existingCodigo);
    } else {
      _remisionesFuture = widget.controller.listarRemisionesParaRegistro();
    }
  }

  void _onRemisionTap(Remision remision) {
    setState(() {
      _selectedRemision = remision;
      _opsFuture = widget.controller.listarOpsDeRemision(
        remision.codigoRemision,
      );
    });
  }

  void _onBackToRemisiones() {
    setState(() {
      _selectedRemision = null;
      _opsFuture = null;
      _remisionesFuture = widget.controller.listarRemisionesParaRegistro();
    });
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.7;
    final showingOps =
        _opsFuture != null ||
        (widget.controller.codigoRemision?.trim().isNotEmpty ?? false);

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
              padding: const EdgeInsets.fromLTRB(8, 8, 20, 8),
              child: Row(
                children: [
                  if (showingOps &&
                      (widget.controller.codigoRemision?.trim().isEmpty ??
                          true))
                    IconButton(
                      onPressed: _onBackToRemisiones,
                      icon: const Icon(Icons.arrow_back_rounded),
                    )
                  else
                    const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          showingOps
                              ? 'Seleccionar OP'
                              : 'Seleccionar remisión',
                          style: TextStyle(
                            fontSize: 20 * context.fontScale,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textBlack,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          showingOps
                              ? (_selectedRemision != null
                                    ? 'Remisión Nº ${_selectedRemision!.codigoRemision}'
                                    : 'Elige un artículo para la no conformidad.')
                              : 'Elige la remisión y luego el OP.',
                          style: TextStyle(
                            fontSize: 13 * context.fontScale,
                            color: AppColors.textGrey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: showingOps
                  ? SeleccionarOpNoconformidadOpsList(
                      // Fix: lista OPs + buscador en widget propio; sheet solo orquesta pasos.
                      future: _opsFuture!,
                      errorMessage: widget.controller.errorMessage,
                      onSelect: (item) => Navigator.of(context).pop(item),
                    )
                  : SeleccionarOpNoconformidadRemisionesList(
                      // Fix: remisiones + buscador en widget propio; sheet solo orquesta.
                      future: _remisionesFuture,
                      errorMessage: widget.controller.errorMessage,
                      onSelect: _onRemisionTap,
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
