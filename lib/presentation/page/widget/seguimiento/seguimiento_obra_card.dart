import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_adjunto.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/widgets/seguimiento_imagenes_grid.dart';

// Fix: card de un seguimiento del backend (autor, fecha, texto y fotos por url).
class SeguimientoObraCard extends StatefulWidget {
  const SeguimientoObraCard({
    super.key,
    required this.controller,
    required this.seguimiento,
  });

  final SeguimientoController controller;
  final SeguimientoObra seguimiento;

  @override
  State<SeguimientoObraCard> createState() => _SeguimientoObraCardState();
}

class _SeguimientoObraCardState extends State<SeguimientoObraCard> {
  // Fix: se pide una vez al montar la card (no en cada build).
  Future<List<SeguimientoAdjunto>>? _adjuntos;

  @override
  void initState() {
    super.initState();
    if (widget.seguimiento.hasAttachments) {
      _adjuntos = widget.controller.cargarAdjuntos(widget.seguimiento.code);
    }
  }

  String _subtitulo() {
    final fecha = widget.seguimiento.createdAt;
    final tipo = widget.seguimiento.typeName;
    return [
      if (fecha != null) formatearFechaSeguimientoSinHora(fecha),
      if (tipo.isNotEmpty) tipo,
    ].join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    final seguimiento = widget.seguimiento;
    final autor = seguimiento.createdByName.isNotEmpty
        ? seguimiento.createdByName
        : 'Usuario';
    final adjuntos = _adjuntos;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: AppBorderRadius.circular,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 18,
                  child: Image.asset('assets/icons/Usuario.png'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        autor,
                        style: TextStyle(
                          fontSize: AppFontSizes.body * context.fontScale,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      Text(
                        _subtitulo(),
                        style: TextStyle(
                          fontSize: AppFontSizes.caption * context.fontScale,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            if (seguimiento.description.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(
                seguimiento.description,
                style: TextStyle(
                  fontSize: AppFontSizes.body * context.fontScale,
                ),
              ),
            ],
            if (adjuntos != null) ...[
              const SizedBox(height: 10),
              _AdjuntosSeguimiento(future: adjuntos),
            ],
            if (seguimiento.isFromRemision &&
                !widget.controller.esContextoRemision) ...[
              const SizedBox(height: 8),
              Chip(
                visualDensity: VisualDensity.compact,
                avatar: Icon(
                  Icons.description_outlined,
                  size: 16,
                  color: AppColors.secondary,
                ),
                label: Text(
                  'Remisión Nº ${seguimiento.remisionCode}',
                  style: TextStyle(
                    fontSize: AppFontSizes.caption * context.fontScale,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AdjuntosSeguimiento extends StatelessWidget {
  const _AdjuntosSeguimiento({required this.future});

  final Future<List<SeguimientoAdjunto>> future;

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
        if (urls.isEmpty) {
          return Text(
            'No se pudieron cargar las fotos',
            style: TextStyle(
              fontSize: AppFontSizes.caption * context.fontScale,
              color: AppColors.textGrey,
            ),
          );
        }
        return SeguimientoImagenesGrid(rutas: urls);
      },
    );
  }
}
