import 'package:flutter/material.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: modal de OPs en widget dedicado; la page no carga el mock ni mezcla fetch.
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
  late final Future<List<DetallesRemisionDetalles>> _future = widget.controller
      .listarOpcionesRegistro();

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
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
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
                    'Elige un artículo para registrar la no conformidad.',
                    style: TextStyle(
                      fontSize: 13 * context.fontScale,
                      color: AppColors.textGrey,
                    ),
                  ),
                ],
              ),
            ),
            Flexible(
              child: FutureBuilder<List<DetallesRemisionDetalles>>(
                future: _future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(child: CircularProgressIndicator()),
                    );
                  }

                  final opciones = snapshot.data ?? const [];
                  if (opciones.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
                      child: Text(
                        widget.controller.errorMessage ??
                            'No hay OPs disponibles.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: AppColors.textGrey,
                          fontSize: 14 * context.fontScale,
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.fromLTRB(12, 4, 12, 16),
                    itemCount: opciones.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 4),
                    itemBuilder: (context, index) {
                      final item = opciones[index];
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        leading: CircleAvatar(
                          backgroundColor: AppColors.secondary.withValues(
                            alpha: 0.12,
                          ),
                          child: Icon(
                            Icons.inventory_2_outlined,
                            color: AppColors.secondary,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          'OP ${item.op}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14 * context.fontScale,
                            color: AppColors.primary,
                          ),
                        ),
                        subtitle: Text(
                          item.descripcion,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12 * context.fontScale,
                            color: AppColors.textGrey,
                          ),
                        ),
                        trailing: Icon(
                          Icons.chevron_right,
                          color: AppColors.textGrey,
                        ),
                        onTap: () => Navigator.of(context).pop(item),
                      );
                    },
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
