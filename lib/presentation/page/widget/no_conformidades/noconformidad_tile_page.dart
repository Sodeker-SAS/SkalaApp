import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalle_expandido.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_noconformidad_ui.dart';

class NoconformidadTilePage extends StatefulWidget {
  const NoconformidadTilePage({
    super.key,
    required this.item,
    required this.iconBg,
    required this.cardBorder,
    required this.cardRadius,
    this.showRemision = false,
  });

  final Noconformidad item;
  // Fix: en el tab de la obra se muestra la remisión de la NC.
  final bool showRemision;
  final Color iconBg;
  final Color cardBorder;
  final BorderRadius cardRadius;

  @override
  State<NoconformidadTilePage> createState() => _NoconformidadTilePageState();
}

class _NoconformidadTilePageState extends State<NoconformidadTilePage> {
  bool _expandido = false;

  Noconformidad get item => widget.item;

  void _alternarExpansion() => setState(() => _expandido = !_expandido);

  bool get _tieneDetalle =>
      item.observacion.trim().isNotEmpty || item.imagenPaths.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final colorEstado = EstadoNoconformidadColorUtils.colorDe(item.estado);
    final labelEstado = estadoNoconformidadLabel(item.estado);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: _tieneDetalle ? _alternarExpansion : null,
            borderRadius: widget.cardRadius,
            child: _NcCardShell(
              colorFranja: colorEstado,
              cardBorder: widget.cardBorder,
              cardRadius: widget.cardRadius,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: colorEstado.withValues(alpha: 0.12),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.warning_amber_rounded,
                            size: 24,
                            color: colorEstado,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            'OP ${item.displayOp}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14 * context.fontScale,
                              color: AppColors.primary,
                              height: 1.2,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: colorEstado.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            labelEstado,
                            style: TextStyle(
                              color: colorEstado,
                              fontWeight: FontWeight.w700,
                              fontSize: 10 * context.fontScale,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _MetaFilaNc(
                      icon: Icons.article_outlined,
                      texto: item.descripcion.toUpperCase(),
                    ),
                    if (widget.showRemision &&
                        item.codigoRemision.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      _MetaFilaNc(
                        icon: Icons.receipt_long_outlined,
                        texto: 'REMISIÓN N. ${item.codigoRemision}',
                      ),
                    ],
                    const SizedBox(height: 6),

                    if (_tieneDetalle) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Icon(
                            _expandido
                                ? Icons.keyboard_arrow_up
                                : Icons.keyboard_arrow_down,
                            size: 20,
                            color: AppColors.textGrey,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
        AnimatedCrossFade(
          firstChild: const SizedBox.shrink(),
          secondChild: DetalleExpandidoNc(
            item: item,
            iconBg: widget.iconBg,
            cardBorder: widget.cardBorder,
            cardRadius: widget.cardRadius,
          ),
          crossFadeState: _expandido
              ? CrossFadeState.showSecond
              : CrossFadeState.showFirst,
          duration: const Duration(milliseconds: 200),
          sizeCurve: Curves.easeInOut,
        ),
      ],
    );
  }
}

class _NcCardShell extends StatelessWidget {
  const _NcCardShell({
    required this.colorFranja,
    required this.cardBorder,
    required this.cardRadius,
    required this.child,
  });

  final Color colorFranja;
  final Color cardBorder;
  final BorderRadius cardRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: cardRadius,
        border: Border.all(color: cardBorder),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(width: 5, color: colorFranja),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}

class _MetaFilaNc extends StatelessWidget {
  const _MetaFilaNc({required this.icon, required this.texto});

  final IconData icon;
  final String texto;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: AppColors.secondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            texto,
            style: TextStyle(
              color: AppColors.textGrey,
              fontSize: 12 * context.fontScale,
              height: 1.35,
            ),
          ),
        ),
      ],
    );
  }
}
