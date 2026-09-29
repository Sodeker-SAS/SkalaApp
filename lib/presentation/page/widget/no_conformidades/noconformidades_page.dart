import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/page/widget/no_conformidades/noconfomidad_estado_vacio_page.dart';
import 'package:skala/presentation/page/widget/no_conformidades/noconformidad_tile_page.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/widgets/remision_header.dart';
import 'package:skala/presentation/widgets/seleccionar_op_noconformidad_sheet.dart';

// Fix: Scope cablea controller vía DI; la page no instancia repos ni mocks.
class NoconformidadesScope extends StatefulWidget {
  const NoconformidadesScope({
    super.key,
    this.obra,
    this.codigoRemision,
    this.showHeader = true,
    this.showActions = true,
  });

  final Obra? obra;
  final String? codigoRemision;
  // Fix: false dentro del tab del detalle de remisión (ya tiene su header).
  final bool showHeader;
  // Fix: en la remisión solo se consultan; se registran desde el tab de la obra.
  final bool showActions;
  @override
  State<NoconformidadesScope> createState() => _NoconformidadesScopeState();
}

class _NoconformidadesScopeState extends State<NoconformidadesScope> {
  late final NoconformidadesController
  _controller = createNoconformidadesController(
    codigoRemision: widget.codigoRemision,
    // Fix: menú de obra → OPs de todas las remisiones sin abrir una remisión.
    consecutivoObra: widget.obra?.referencia,
  );
  @override
  void initState() {
    super.initState();
    _controller.cargar();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return NoconformidadesPage(
      controller: _controller,
      obra: widget.obra,
      showHeader: widget.showHeader,
      showActions: widget.showActions,
    );
  }
}

class NoconformidadesPage extends StatelessWidget {
  const NoconformidadesPage({
    super.key,
    required this.controller,
    this.obra,
    this.showHeader = true,
    this.showActions = true,
  });

  final NoconformidadesController controller;
  final Obra? obra;
  final bool showHeader;
  final bool showActions;

  // Fix: tintes alineados con registrar_noconformidad_page (módulo NC coherente).
  static final _iconBg = AppColors.secondary.withValues(alpha: 0.12);
  static final _cardBorder = Colors.grey.shade200;
  static const _cardRadius = BorderRadius.all(Radius.circular(14));

  // Fix: NC usa modo=codigo (no busca remisión); luego registra y guarda.
  Future<void> _escanearYRegistrar(BuildContext context) async {
    final codigo = await context.push<String>('/scaner?modo=codigo');
    if (codigo == null || !context.mounted) return;
    await _abrirRegistroConCodigo(context, codigo);
  }

  // Fix: FAB + lista OPs → mismo destino que el escaneo (registro NC).
  Future<void> _seleccionarOpYRegistrar(BuildContext context) async {
    final detalle = await showSeleccionarOpNoconformidadSheet(
      context,
      controller: controller,
    );
    if (detalle == null || !context.mounted) return;
    // Fix: GET /etiqueta necesita codigo_producto; `op` es orden_produccion.
    await _abrirRegistroConCodigo(context, detalle.recepcionKey);
  }

  Future<void> _abrirRegistroConCodigo(
    BuildContext context,
    String codigo,
  ) async {
    // Fix: buscarPorCodigo ahora consulta GET /etiqueta (antes era cache en
    // memoria, casi instantáneo); sin feedback, el hueco tras cerrar el
    // escáner/sheet parecía que la app se había colgado.
    final navigator = Navigator.of(context);
    AppAlertDialog.showCargaBloqueante(
      context: context,
      fontScale: context.fontScale,
      titulo: 'Buscando...',
      subtitulo: 'Consultando el artículo escaneado',
    );
    final borrador = await controller.buscarPorCodigo(codigo);
    if (navigator.canPop()) navigator.pop();
    if (!context.mounted) return;
    if (borrador == null) {
      if (controller.errorMessage != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(controller.errorMessage!)));
      }
      return;
    }

    final guardada = await context.push<Noconformidad>(
      '/noconformidad_registro',
      extra: borrador,
    );
    if (guardada == null || !context.mounted) return;
    controller.guardar(guardada);
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    final titulo = obra?.nombreobra ?? 'No conformidades';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.remisionBodyBackground,
        body: Column(
          children: [
            if (showHeader)
              RemisionHeader(
                height: headerTotal,
                onBack: () => context.pop(),
                title: titulo,
                compactTypography: true,
              ),
            Expanded(
              child: ListenableBuilder(
                listenable: controller,
                builder: (context, _) => _buildBody(context),
              ),
            ),
          ],
        ),
        // Fix: FAB + encima del escáner; abre modal de OPs sin quitar el flujo QR.
        floatingActionButton: !showActions
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Material(
                    elevation: 4,
                    shadowColor: AppColors.primary.withValues(alpha: 0.3),
                    shape: const CircleBorder(),
                    color: AppColors.primary,
                    child: InkWell(
                      onTap: () => _seleccionarOpYRegistrar(context),
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 64,
                        height: 64,
                        child: Icon(
                          Icons.add,
                          size: 28,
                          color: AppColors.textWhite,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Material(
                    elevation: 6,
                    shadowColor: AppColors.secondary.withValues(alpha: 0.35),
                    shape: const CircleBorder(),
                    color: AppColors.secondary,
                    child: InkWell(
                      onTap: () => _escanearYRegistrar(context),
                      customBorder: const CircleBorder(),
                      child: SizedBox(
                        width: 70,
                        height: 70,
                        child: Icon(
                          Icons.qr_code_scanner,
                          size: 30,
                          color: AppColors.textWhite,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (controller.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    // Fix: error de escaneo usa snackbar; no tapa la lista si ya hay items.
    if (controller.errorMessage != null && controller.items.isEmpty) {
      return NoconfomidadEstadoVacioPage(
        icon: Icons.error_outline,
        iconColor: AppColors.danger,
        titulo: 'No se pudo cargar',
        mensaje: controller.errorMessage!,
        iconBg: AppColors.danger.withValues(alpha: 0.1),
      );
    }

    final items = controller.items;
    if (items.isEmpty) {
      return NoconfomidadEstadoVacioPage(
        icon: Icons.qr_code_scanner,
        iconColor: AppColors.secondary,
        titulo: 'Sin no conformidades',
        mensaje:
            'Escanea el código QR de un artículo para registrar una no conformidad.',
        iconBg: _iconBg,
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 96),
      children: [
        _ResumenLista(total: items.length),
        const SizedBox(height: 12),
        ...items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: NoconformidadTilePage(
              key: ValueKey(item.id),
              item: item,
              iconBg: _iconBg,
              cardBorder: _cardBorder,
              cardRadius: _cardRadius,
            ),
          ),
        ),
      ],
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
