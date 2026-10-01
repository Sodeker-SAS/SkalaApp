import 'package:flutter/material.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/noconformidad/novedad_instalacion.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/presentation/controller/novedades_instalacion_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/widgets/seguimiento_imagenes_grid.dart';

// Fix: tarjeta de una NC del backend (mismo estilo que las locales: franja
// de color, OP y chip de estado) con descripción, fecha, autor y fotos.
class NovedadInstalacionTile extends StatefulWidget {
  const NovedadInstalacionTile({
    super.key,
    required this.controller,
    required this.novedad,
    required this.cardBorder,
    required this.cardRadius,
  });

  final NovedadesInstalacionController controller;
  final NovedadInstalacion novedad;
  final Color cardBorder;
  final BorderRadius cardRadius;

  @override
  State<NovedadInstalacionTile> createState() => _NovedadInstalacionTileState();
}

class _NovedadInstalacionTileState extends State<NovedadInstalacionTile> {
  // Fix: fotos pedidas una vez al montar la tarjeta (el controller las guarda
  // en caché); si fallan, se reintenta tocando el aviso.
  Future<List<SeguimientoAdjunto>>? _adjuntos;

  @override
  void initState() {
    super.initState();
    if (widget.novedad.hasAttachments) _pedirAdjuntos();
  }

  void _pedirAdjuntos() {
    final code = widget.novedad.code;
    final cached = widget.controller.adjuntosEnCache(code);
    _adjuntos = cached != null
        ? Future.value(cached)
        : widget.controller.cargarAdjuntos(code);
  }

  void _reintentarAdjuntos() => setState(_pedirAdjuntos);

  @override
  Widget build(BuildContext context) {
    final novedad = widget.novedad;
    final color = novedad.isPending ? AppColors.danger : AppColors.success;
    final fecha = novedad.date;
    final meta = [
      if (fecha != null) formatearFechaHoraFirma(fecha),
      if (novedad.createdByName.isNotEmpty) novedad.createdByName,
    ].join(' • ');
    final adjuntos = _adjuntos;
    // Fix: remisión(es) de la OP, solo en el tab de la obra.
    final remisiones = widget.controller.showRemision
        ? widget.controller.remisionesDe(novedad.productionOrder)
        : const <String>[];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: widget.cardRadius,
        border: Border.all(color: widget.cardBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.warning_amber_rounded, color: color),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'OP ${novedad.productionOrder}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14 * context.fontScale,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        _EstadoChip(label: novedad.statusName, color: color),
                      ],
                    ),
                    if (remisiones.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 16,
                            color: AppColors.textGrey,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'REMISIÓN N. ${remisiones.join(', ')}',
                              style: TextStyle(
                                fontSize: 12 * context.fontScale,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textGrey,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    if (meta.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        meta,
                        style: TextStyle(
                          fontSize: 11 * context.fontScale,
                          color: AppColors.textGrey,
                        ),
                      ),
                    ],
                    if (novedad.description.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Text(
                        novedad.description,
                        style: TextStyle(fontSize: 13 * context.fontScale),
                      ),
                    ],
                    if (adjuntos != null) ...[
                      const SizedBox(height: 10),
                      _AdjuntosNovedad(
                        future: adjuntos,
                        onRetry: _reintentarAdjuntos,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EstadoChip extends StatelessWidget {
  const _EstadoChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (label.isEmpty) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: 10 * context.fontScale,
        ),
      ),
    );
  }
}

class _AdjuntosNovedad extends StatelessWidget {
  const _AdjuntosNovedad({required this.future, required this.onRetry});

  final Future<List<SeguimientoAdjunto>> future;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<SeguimientoAdjunto>>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const AspectRatio(
            aspectRatio: 2,
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        final urls = (snapshot.data ?? const [])
            .map((adjunto) => adjunto.url)
            .toList();
        if (snapshot.hasError || urls.isEmpty) {
          // Fix: antes el fallo era definitivo; ahora se puede reintentar.
          return InkWell(
            onTap: onRetry,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(Icons.refresh, size: 16, color: AppColors.secondary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'No se pudieron cargar las fotos, toca para reintentar',
                      style: TextStyle(
                        fontSize: 11 * context.fontScale,
                        color: AppColors.textGrey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        // Fix: mismo collage + visor que seguimientos (acepta urls).
        return SeguimientoImagenesGrid(rutas: urls);
      },
    );
  }
}
