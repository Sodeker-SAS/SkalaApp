import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/seguimiento/seguimiento_obra.dart';
import 'package:skala/presentation/controller/seguimiento_controller.dart';
import 'package:skala/presentation/page/widget/seguimiento/seguimiento_composer_page.dart';
import 'package:skala/presentation/page/widget/seguimiento/seguimiento_observacion_post_card.dart';
import 'package:skala/presentation/page/widget/seguimiento/seguimiento_obra_card.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: scope crea/dispose el controller; la ruta y la page no lo instanician a mano.
class SeguimientoScope extends StatefulWidget {
  const SeguimientoScope({
    super.key,
    this.showHeader = true,
    this.codigoRemisionContexto,
    this.consecutivoObra,
  });

  final bool showHeader;
  final String? codigoRemisionContexto;
  // Fix: sin consecutivoObra el sheet de remisiones quedaba vacío (antes usaba '_').
  final String? consecutivoObra;

  @override
  State<SeguimientoScope> createState() => _SeguimientoScopeState();
}

class _SeguimientoScopeState extends State<SeguimientoScope> {
  // Fix: DI inyecta use cases; store compartido filtra por remisión cuando aplica.
  late final SeguimientoController _controller = createSeguimientoController(
    codigoRemisionContexto: widget.codigoRemisionContexto,
    consecutivoObra: widget.consecutivoObra,
  );

  @override
  void initState() {
    super.initState();
    _controller.cargarPublicaciones();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SeguimientoPage(
      showHeader: widget.showHeader,
      seguimientoController: _controller,
    );
  }
}

class SeguimientoPage extends StatefulWidget {
  const SeguimientoPage({
    super.key,
    this.showHeader = true,
    required this.seguimientoController,
  });

  final SeguimientoController seguimientoController;
  final bool showHeader;

  @override
  State<SeguimientoPage> createState() => _SeguimientoPageState();
}

class _SeguimientoPageState extends State<SeguimientoPage> {
  SeguimientoController get _controller => widget.seguimientoController;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;

    final body = ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => _buildSeguimientoBody(context),
    );

    if (!widget.showHeader) {
      // Fix: sin Scaffold propio en modo embebido; TabBarView ya vive dentro del Scaffold del padre.
      return ColoredBox(color: AppColors.background, child: body);
    }

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        // Fix: en iOS describe el fondo; dark → hora/batería en blanco.
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            RemisionHeader(
              height: headerTotal,
              onBack: () => context.pop(),
              title: 'Seguimiento',
              compactTypography: true,
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }

  // Fix: layout tipo chat — lista/empty state + composer fijo inferior.
  Widget _buildSeguimientoBody(BuildContext context) {
    return Column(
      children: [
        Expanded(child: _buildPublicaciones(context)),
        SafeArea(
          top: false,
          child: SeguimientoComposerPage(
            controller: _controller,
            // Fix: seguimientos de remisión se publican desde su tab; en la
            // obra ya no se adjuntan remisiones (se registran como de la obra).
            mostrarOpcionRemisiones: false,
          ),
        ),
      ],
    );
  }

  Widget _buildPublicaciones(BuildContext context) {
    if (_controller.cargandoPublicaciones) {
      return const Center(child: CircularProgressIndicator());
    }

    final publicaciones = _controller.publicaciones;
    // Fix: arriba las locales y luego las del backend (obra o remisión).
    final seguimientosObra = _controller.usaSeguimientosRemotos
        ? _controller.seguimientosRemotos
        : const <SeguimientoObra>[];
    if (publicaciones.isEmpty && seguimientosObra.isEmpty) {
      return _buildEmptyState(context);
    }

    return ListView.separated(
      controller: _controller.listScrollController,
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      itemCount: publicaciones.length + seguimientosObra.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index < publicaciones.length) {
          return SeguimientoObservacionPostCard(
            controller: _controller,
            publicacion: publicaciones[index],
          );
        }
        final seguimiento = seguimientosObra[index - publicaciones.length];
        return SeguimientoObraCard(
          key: ValueKey('seguimiento_obra_${seguimiento.code}'),
          controller: _controller,
          seguimiento: seguimiento,
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Image.asset(
            'assets/icons/sin_seguimiento.png',
            width: 88,
            height: 88,
          ),
          const SizedBox(height: 12),
          Text(
            'Sin seguimiento',
            style: TextStyle(
              fontSize: AppFontSizes.subtitle * context.fontScale,
              fontWeight: FontWeight.w500,
              color: AppColors.textBlack,
            ),
          ),
        ],
      ),
    );
  }
}
