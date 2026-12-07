import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';

class OpcionAdjuntar extends StatelessWidget {
  const OpcionAdjuntar({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: AppColors.textBlack, size: 28),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16 * context.fontScale,
          fontWeight: FontWeight.w600,
          color: AppColors.textBlack,
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 13 * context.fontScale,
          color: AppColors.textGrey,
        ),
      ),
      onTap: onTap,
    );
  }
}

Future<void> showSeleccionarRemisionAdjuntoSheet(
  BuildContext context, {
  required SeguimientoController controller,
}) {
  // Fix: abrir sheet ya y cargar con use case; el ListenableBuilder muestra loading.
  unawaited(controller.cargarRemisionesParaAdjuntar());

  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _SeleccionarRemisionAdjuntoSheet(controller: controller);
    },
  );
}

class _SeleccionarRemisionAdjuntoSheet extends StatelessWidget {
  const _SeleccionarRemisionAdjuntoSheet({required this.controller});

  final SeguimientoController controller;

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.65;

    return Container(
      constraints: BoxConstraints(maxHeight: maxHeight),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final remisiones = controller.remisionesParaAdjuntar;

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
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
                  child: Text(
                    'Remisiones',
                    style: TextStyle(
                      fontSize: 20 * context.fontScale,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                if (controller.cargandoRemisiones)
                  const Expanded(
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (controller.errorRemisiones != null)
                  Expanded(
                    child: Center(
                      child: Text(
                        controller.errorRemisiones!,
                        style: TextStyle(color: AppColors.danger),
                      ),
                    ),
                  )
                else if (remisiones.isEmpty)
                  const Expanded(
                    child: Center(child: Text('No hay remisiones')),
                  )
                else
                  Expanded(
                    child: ListView.separated(
                      itemCount: remisiones.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final remision = remisiones[index];
                        final seleccionada = controller.remisionesAdjuntas.any(
                          (r) => r.codigoRemision == remision.codigoRemision,
                        );
                        return _RemisionTile(
                          remision: remision,
                          seleccionada: seleccionada,
                          onTap: () {
                            // Fix: multi-selección; al publicar el post se ve en cada remisión elegida.
                            if (seleccionada) {
                              controller.quitarRemisionAdjunta(remision);
                            } else {
                              controller.seleccionarRemisionAdjunta(remision);
                            }
                          },
                        );
                      },
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
                  child: SizedBox(
                    height: 55,
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: Text(
                        'Listo',
                        style: TextStyle(
                          fontSize: 18 * context.fontScale,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _RemisionTile extends StatelessWidget {
  const _RemisionTile({
    required this.remision,
    required this.seleccionada,
    required this.onTap,
  });

  final Remision remision;
  final bool seleccionada;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(
        seleccionada ? Icons.check_circle : Icons.description_outlined,
        color: AppColors.secondary,
      ),
      title: Text(
        'Nº ${remision.codigoRemision}',
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 15 * context.fontScale,
        ),
      ),
      subtitle: Text(
        formatearFechaSinHora(remision.fechaRemision),
        style: TextStyle(
          color: AppColors.textGrey,
          fontSize: 13 * context.fontScale,
        ),
      ),
      onTap: onTap,
    );
  }
}
