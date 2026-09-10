import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/domian/entities/listado_estructuras.dart';
import 'package:skala/presentation/page/widget/listado_estructura/estructura_avance_ring_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';

// Fix: extraído de remisiones_obra_listado_page.dart para respetar el límite
// de 300 líneas por archivo. Detalles (OPs) de la remisión expandida, en la
// misma pantalla (sin navegar); mismo diseño de card que EstructuraListadoItemPage.
class DetalleOpInlineList extends StatelessWidget {
  const DetalleOpInlineList({
    super.key,
    required this.future,
    this.filterDetalles,
    this.onAfterInstalar,
  });

  final Future<List<DetallesRemisionDetalles>>? future;
  // Fix: Bajo/Medio/Completo filtra OPs por % instalación (controller).
  final List<DetallesRemisionDetalles> Function(List<DetallesRemisionDetalles>)?
  filterDetalles;
  // Fix: al volver de /instalar se recargan detalles para actualizar el anillo.
  final Future<void> Function()? onAfterInstalar;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: FutureBuilder<List<DetallesRemisionDetalles>>(
        future: future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            );
          }

          final raw = snapshot.data ?? const [];
          final detalles = filterDetalles?.call(raw) ?? raw;
          if (detalles.isEmpty) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                raw.isEmpty
                    ? 'Sin artículos en esta remisión'
                    : 'No hay resultados con este filtro',
                style: TextStyle(
                  fontSize: 12 * context.fontScale,
                  color: AppColors.textGrey,
                ),
              ),
            );
          }

          return Column(
            children: [
              for (final detalle in detalles)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: _DetalleOpCard(
                    detalle: detalle,
                    onAfterInstalar: onAfterInstalar,
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

// Fix: navega a /instalar con codigo_producto + specs API (alto/ancho/vidrio/acabado).
class _DetalleOpCard extends StatelessWidget {
  const _DetalleOpCard({
    required this.detalle,
    this.onAfterInstalar,
  });

  final DetallesRemisionDetalles detalle;
  final Future<void> Function()? onAfterInstalar;

  Future<void> _abrirInstalacion(BuildContext context) async {
    // Fix: header 2 líneas + panel de specs con datos reales del detalle.
    final subtitle = detalle.descripcion.trim();
    await context.push(
      '/instalar',
      extra: ListadoEstructuras(
        referencia: detalle.op,
        ubicacion: subtitle.isEmpty ? null : subtitle,
        alto: detalle.alto,
        ancho: detalle.ancho,
        vidrio: detalle.vidrio,
        color: detalle.color,
        porcentajeInstalacion: detalle.porcentajeInstalacion,
      ),
    );
    // Fix: sin refresh el FutureBuilder seguía con el % cacheado al expandir.
    if (!context.mounted) return;
    await onAfterInstalar?.call();
  }

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final color = colorBadgePorcentaje(detalle.porcentajeInstalacion);

    return Material(
      elevation: 1,
      shadowColor: Colors.black.withValues(alpha: 0.06),
      borderRadius: AppBorderRadius.circular,
      clipBehavior: Clip.antiAlias,
      color: AppColors.remisionBodyBackground,
      child: InkWell(
        onTap: () => _abrirInstalacion(context),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                width: 4,
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: const BorderRadius.only(
                    topLeft: AppBorderRadius.radius,
                    bottomLeft: AppBorderRadius.radius,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(
                          color: color.withValues(alpha: 0.12),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.grid_view_rounded,
                          color: color,
                          size: 18,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              detalle.op,
                              style: TextStyle(
                                fontSize: 13 * fontScale,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textBlack,
                              ),
                            ),
                            const SizedBox(height: 4),
                            _DetalleOpInfoRow(
                              icon: Icons.description_outlined,
                              text: detalle.descripcion,
                            ),
                            _DetalleOpInfoRow(
                              icon: Icons.format_list_numbered_rounded,
                              text: 'Cantidad: ${detalle.cantidad}',
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      EstructuraAvanceRingPage(
                        porcentaje: detalle.porcentajeInstalacion,
                        color: color,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DetalleOpInfoRow extends StatelessWidget {
  const _DetalleOpInfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Icon(icon, size: 13, color: AppColors.textGrey),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11 * context.fontScale,
                color: AppColors.textGrey,
                height: 1.25,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
