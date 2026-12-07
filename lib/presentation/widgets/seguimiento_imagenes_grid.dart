import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/page/seguimiento_imagen_viewer_page.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/widgets/seguimiento_imagen.dart';

/// Fix: collage de fotos al estilo del mock Novedades (cover + proporciones).
class SeguimientoImagenesGrid extends StatelessWidget {
  const SeguimientoImagenesGrid({
    super.key,
    required this.rutas,
    this.spacing = 4,
  });

  final List<String> rutas;
  final double spacing;

  static const _maxVisibles = 4;

  void _abrirVisor(BuildContext context, int indice) {
    openSeguimientoImagenViewer(context, rutas: rutas, indiceInicial: indice);
  }

  @override
  Widget build(BuildContext context) {
    if (rutas.isEmpty) return const SizedBox.shrink();

    if (rutas.length == 1) {
      // Fix: una sola foto ancha tipo mock (relación ~2:1).
      return AspectRatio(
        aspectRatio: 2,
        child: _CeldaImagen(
          ruta: rutas.first,
          onTap: () => _abrirVisor(context, 0),
        ),
      );
    }

    // Fix: 3 fotos = franja ancha arriba + 2 cuadrados abajo (misma altura de fila).
    if (rutas.length == 3) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AspectRatio(
            aspectRatio: 2,
            child: _CeldaImagen(
              ruta: rutas[0],
              onTap: () => _abrirVisor(context, 0),
            ),
          ),
          SizedBox(height: spacing),
          AspectRatio(
            aspectRatio: 2,
            child: Row(
              children: [
                Expanded(
                  child: _CeldaImagen(
                    ruta: rutas[1],
                    onTap: () => _abrirVisor(context, 1),
                  ),
                ),
                SizedBox(width: spacing),
                Expanded(
                  child: _CeldaImagen(
                    ruta: rutas[2],
                    onTap: () => _abrirVisor(context, 2),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final visibles = rutas.take(_maxVisibles).toList();
    final extra = rutas.length - _maxVisibles;

    return LayoutBuilder(
      builder: (context, constraints) {
        final cellW = (constraints.maxWidth - spacing) / 2;
        final rows = <Widget>[];

        for (var row = 0; row < 2; row++) {
          final start = row * 2;
          if (start >= visibles.length) break;

          final children = <Widget>[];
          for (var col = 0; col < 2; col++) {
            final index = start + col;
            if (index >= visibles.length) {
              children.add(SizedBox(width: cellW));
              continue;
            }

            final esUltimaConOverlay = index == _maxVisibles - 1 && extra > 0;
            children.add(
              SizedBox(
                width: cellW,
                height: cellW,
                child: _CeldaImagen(
                  ruta: visibles[index],
                  overlayText: esUltimaConOverlay ? '+$extra' : null,
                  onTap: () => _abrirVisor(context, index),
                ),
              ),
            );
            if (col == 0) children.add(SizedBox(width: spacing));
          }

          rows.add(Row(children: children));
          if (row == 0 && visibles.length > 2) {
            rows.add(SizedBox(height: spacing));
          }
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: rows,
        );
      },
    );
  }
}

class _CeldaImagen extends StatelessWidget {
  const _CeldaImagen({
    required this.ruta,
    required this.onTap,
    this.overlayText,
  });

  final String ruta;
  final VoidCallback onTap;
  final String? overlayText;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: AppBorderRadius.circular,
      child: Material(
        color: Colors.black12,
        child: InkWell(
          onTap: onTap,
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Fix: cover como en el mock — la celda se llena sin bandas grises.
              SeguimientoImagen(
                source: ruta,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Colors.black26,
                  child: Icon(Icons.broken_image_outlined, color: Colors.white),
                ),
              ),
              if (overlayText != null)
                ColoredBox(
                  color: Colors.black.withValues(alpha: 0.45),
                  child: Center(
                    child: Text(
                      overlayText!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.w600,
                      ),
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
