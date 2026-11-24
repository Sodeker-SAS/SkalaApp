import 'package:material_ui/material_ui.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/controller/novedades_instalacion_controller.dart';
import 'package:skala/presentation/page/widget/no_conformidades/noconfomidad_estado_vacio_page.dart';
import 'package:skala/presentation/page/widget/no_conformidades/noconformidad_tile_page.dart';
import 'package:skala/presentation/page/widget/no_conformidades/novedad_instalacion_tile.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Refactor: cuerpo del tab NC extraído de noconformidades_page.dart (≤300).
// Fix: arriba las pendientes de envío (locales, sin red) y luego las del
// backend (por OP de la remisión u obra); deslizar hacia abajo recarga.
class NoconformidadesLista extends StatelessWidget {
  const NoconformidadesLista({
    super.key,
    required this.controller,
    required this.novedadesController,
    required this.iconBg,
    required this.cardBorder,
    required this.cardRadius,
  });

  final NoconformidadesController controller;
  final NovedadesInstalacionController novedadesController;
  final Color iconBg;
  final Color cardBorder;
  final BorderRadius cardRadius;

  Future<void> _recargar() =>
      Future.wait([controller.cargar(), novedadesController.cargar()]);

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([controller, novedadesController]),
      builder: (context, _) => _buildBody(context),
    );
  }

  Widget _buildBody(BuildContext context) {
    // Fix: enviadas ya vienen del backend; aquí solo las que siguen en cola.
    final pendientes = controller.items
        .where((item) => item.syncedAt == null)
        .toList();
    final novedades = novedadesController.items;
    final cargando = controller.cargando || novedadesController.cargando;

    if (cargando && pendientes.isEmpty && novedades.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (pendientes.isEmpty && novedades.isEmpty) {
      // Fix: si el backend cortó (429) no es "sin NC": se muestra el aviso.
      final error =
          novedadesController.errorMessage ??
          (novedadesController.incompleto
              ? 'El servidor está ocupado. Desliza hacia abajo para reintentar.'
              : null);
      return RefreshIndicator(
        onRefresh: _recargar,
        child: ListView(
          children: [
            const SizedBox(height: 60),
            error != null
                ? NoconfomidadEstadoVacioPage(
                    icon: Icons.error_outline,
                    iconColor: AppColors.danger,
                    titulo: 'No se pudo cargar',
                    mensaje: error,
                    iconBg: AppColors.danger.withValues(alpha: 0.1),
                  )
                : NoconfomidadEstadoVacioPage(
                    icon: Icons.qr_code_scanner,
                    iconColor: AppColors.secondary,
                    titulo: 'Sin no conformidades',
                    mensaje:
                        'Escanea el código QR de un artículo para registrar una no conformidad.',
                    iconBg: iconBg,
                  ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _recargar,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
        children: [
          _ResumenLista(total: pendientes.length + novedades.length),
          if (cargando) ...[
            const SizedBox(height: 8),
            const LinearProgressIndicator(minHeight: 2),
          ],
          if (!cargando && novedadesController.incompleto) ...[
            const SizedBox(height: 8),
            // Fix: el backend cortó por límite de peticiones (429).
            Text(
              'El servidor está ocupado; faltan no conformidades por cargar. '
              'Desliza hacia abajo para reintentar.',
              style: TextStyle(
                fontSize: 12 * context.fontScale,
                color: AppColors.danger,
              ),
            ),
          ],
          const SizedBox(height: 12),
          if (pendientes.isNotEmpty) ...[
            const _TituloSeccion(texto: 'Pendientes de envío'),
            for (final item in pendientes)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: NoconformidadTilePage(
                  key: ValueKey(item.id),
                  item: item,
                  showRemision: novedadesController.showRemision,
                  iconBg: iconBg,
                  cardBorder: cardBorder,
                  cardRadius: cardRadius,
                ),
              ),
          ],
          for (final novedad in novedades)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: NovedadInstalacionTile(
                key: ValueKey('novedad_${novedad.code}'),
                controller: novedadesController,
                novedad: novedad,
                cardBorder: cardBorder,
                cardRadius: cardRadius,
              ),
            ),
        ],
      ),
    );
  }
}

class _TituloSeccion extends StatelessWidget {
  const _TituloSeccion({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        texto,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          fontSize: 12 * context.fontScale,
          color: AppColors.textGrey,
        ),
      ),
    );
  }
}

class _ResumenLista extends StatelessWidget {
  const _ResumenLista({required this.total});

  final int total;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(Icons.report_problem_outlined, size: 18, color: AppColors.primary),
        const SizedBox(width: 8),
        Text(
          'Registros ($total)',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 15 * context.fontScale,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }
}
