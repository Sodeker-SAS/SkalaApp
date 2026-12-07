import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/widgets/seguimiento_imagen.dart';
import 'package:flutter/services.dart';
import 'package:skala/presentation/widgets/status_overlay_visibility.dart';

/// Fix: visor a pantalla completa con zoom y swipe entre fotos del post.
Future<void> openSeguimientoImagenViewer(
  BuildContext context, {
  required List<String> rutas,
  int indiceInicial = 0,
}) {
  return Navigator.of(context).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => SeguimientoImagenViewerPage(
        rutas: rutas,
        indiceInicial: indiceInicial,
      ),
    ),
  );
}

class SeguimientoImagenViewerPage extends StatefulWidget {
  const SeguimientoImagenViewerPage({
    super.key,
    required this.rutas,
    this.indiceInicial = 0,
  });

  final List<String> rutas;
  final int indiceInicial;

  @override
  State<SeguimientoImagenViewerPage> createState() =>
      _SeguimientoImagenViewerPageState();
}

class _SeguimientoImagenViewerPageState
    extends State<SeguimientoImagenViewerPage> {
  late final PageController _pageController;
  late int _indice;

  // Fix: con 2+ fotos → flechas laterales + contador abajo (ya no arriba).
  bool get _esGaleria => widget.rutas.length > 1;

  @override
  void initState() {
    super.initState();
    _indice = widget.indiceInicial.clamp(0, widget.rutas.length - 1);
    _pageController = PageController(initialPage: _indice);
    StatusOverlayVisibility.instance.requestHide();
  }

  @override
  void dispose() {
    StatusOverlayVisibility.instance.releaseHide();
    _pageController.dispose();
    super.dispose();
  }

  void _irA(int index) {
    if (index < 0 || index >= widget.rutas.length) return;
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final puedeAnterior = _esGaleria && _indice > 0;
    final puedeSiguiente = _esGaleria && _indice < widget.rutas.length - 1;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        // Fix: en iOS describe el fondo; dark → hora/batería en blanco.
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          fit: StackFit.expand,
          children: [
            PageView.builder(
              controller: _pageController,
              itemCount: widget.rutas.length,
              onPageChanged: (i) => setState(() => _indice = i),
              itemBuilder: (context, index) {
                return InteractiveViewer(
                  minScale: 1,
                  maxScale: 4,
                  child: Center(
                    child: SeguimientoImagen(
                      source: widget.rutas[index],
                      fit: BoxFit.contain,
                      errorBuilder: (_, _, _) => const Icon(
                        Icons.broken_image_outlined,
                        color: Colors.white54,
                        size: 64,
                      ),
                    ),
                  ),
                );
              },
            ),
            // Fix: X circular arriba a la derecha como en el mock de Novedades.
            SafeArea(
              child: Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, top: 48),
                  child: _CirculoControl(
                    icon: Icons.close,
                    onTap: () => Navigator.of(context).pop(),
                  ),
                ),
              ),
            ),
            // Fix: Positioned evita que InteractiveViewer tape las flechas laterales.
            if (puedeAnterior)
              Positioned(
                left: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _CirculoControl(
                    icon: Icons.chevron_left,
                    onTap: () => _irA(_indice - 1),
                  ),
                ),
              ),
            if (puedeSiguiente)
              Positioned(
                right: 8,
                top: 0,
                bottom: 0,
                child: Center(
                  child: _CirculoControl(
                    icon: Icons.chevron_right,
                    onTap: () => _irA(_indice + 1),
                  ),
                ),
              ),
            // Fix: contador "N de N" abajo (con dots si hay 3+ fotos).
            if (_esGaleria)
              SafeArea(
                child: Align(
                  alignment: Alignment.bottomCenter,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (widget.rutas.length > 2) ...[
                          _IndicadorPuntos(
                            total: widget.rutas.length,
                            activo: _indice,
                          ),
                          const SizedBox(height: 10),
                        ],
                        _BadgeContador(
                          actual: _indice + 1,
                          total: widget.rutas.length,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fix: botón circular semitransparente del mock (cerrar / flechas).
class _CirculoControl extends StatelessWidget {
  const _CirculoControl({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: 0.45),
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, color: Colors.white, size: 22),
        ),
      ),
    );
  }
}

class _IndicadorPuntos extends StatelessWidget {
  const _IndicadorPuntos({required this.total, required this.activo});

  final int total;
  final int activo;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(total, (i) {
        final esActivo = i == activo;
        return Container(
          width: 7,
          height: 7,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: esActivo ? Colors.white : Colors.white38,
          ),
        );
      }),
    );
  }
}

class _BadgeContador extends StatelessWidget {
  const _BadgeContador({required this.actual, required this.total});

  final int actual;
  final int total;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$actual de $total',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
