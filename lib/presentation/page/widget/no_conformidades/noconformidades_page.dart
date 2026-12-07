import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/utils/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/controller/novedades_instalacion_controller.dart';
import 'package:skala/presentation/page/widget/no_conformidades/noconformidades_lista.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/widgets/remision_header.dart';
import 'package:skala/presentation/widgets/seleccionar_op_noconformidad_sheet.dart';
import 'package:skala/presentation/widgets/send_error_alert.dart';

// Fix: Scope cablea controller vía DI; la page no instancia repos ni mocks.
class NoconformidadesScope extends StatefulWidget {
  const NoconformidadesScope({
    super.key,
    this.obra,
    this.codigoRemision,
    this.showHeader = true,
  });

  final Obra? obra;
  final String? codigoRemision;
  // Fix: false dentro del tab del detalle de remisión (ya tiene su header).
  final bool showHeader;
  @override
  State<NoconformidadesScope> createState() => _NoconformidadesScopeState();
}

// Fix: keep-alive dentro del TabBarView: al cambiar de tab no se destruye ni
// vuelve a pedir todo al backend (repetía la ráfaga y provocaba 429).
class _NoconformidadesScopeState extends State<NoconformidadesScope>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  late final NoconformidadesController
  _controller = createNoconformidadesController(
    codigoRemision: widget.codigoRemision,
    // Fix: menú de obra → OPs de todas las remisiones sin abrir una remisión.
    consecutivoObra: widget.obra?.referencia,
  );
  late final NovedadesInstalacionController _novedadesController =
      createNovedadesInstalacionController(
        codigoRemision: widget.codigoRemision,
        consecutivoObra: widget.obra?.referencia,
      );

  StreamSubscription<void>? _changesSubscription;
  Timer? _reloadDebounce;

  @override
  void initState() {
    super.initState();
    _controller.cargar();
    _novedadesController.cargar();
    // Fix: si una NC termina de enviarse con el tab abierto (p. ej. la de
    // recepción), recargar para que no quede como pendiente + enviada.
    _changesSubscription = noconformidadesChanges().listen(
      (_) => _scheduleReload(),
    );
  }

  // Fix: una recepción puede generar varias NC seguidas; una sola recarga
  // (las novedades consultan cada OP y una ráfaga provoca 429).
  void _scheduleReload() {
    _reloadDebounce?.cancel();
    _reloadDebounce = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      _controller.cargar();
      _novedadesController.cargar();
    });
  }

  @override
  void dispose() {
    _changesSubscription?.cancel();
    _reloadDebounce?.cancel();
    _controller.dispose();
    _novedadesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return NoconformidadesPage(
      controller: _controller,
      novedadesController: _novedadesController,
      obra: widget.obra,
      showHeader: widget.showHeader,
    );
  }
}

class NoconformidadesPage extends StatelessWidget {
  const NoconformidadesPage({
    super.key,
    required this.controller,
    required this.novedadesController,
    this.obra,
    this.showHeader = true,
  });

  final NoconformidadesController controller;
  // Fix: NC del backend (por OP); `controller` queda para registro y cola.
  final NovedadesInstalacionController novedadesController;
  final Obra? obra;
  final bool showHeader;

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
    // Fix: ahora también envía al backend (fotos incluidas); feedback + error.
    AppAlertDialog.showCargaBloqueante(
      context: context,
      fontScale: context.fontScale,
      titulo: 'Enviando...',
      subtitulo: 'Registrando la no conformidad',
    );
    final ok = await controller.guardar(guardada);
    if (navigator.canPop()) navigator.pop();
    if (ok) {
      // Fix: recarga locales (sale de "pendientes") y la lista del backend.
      controller.cargar();
      novedadesController.cargar();
      return;
    }
    if (!context.mounted) return;
    // Fix: alerta (no SnackBar) para que se vea qué campo pidió el backend.
    await SendErrorAlert.show(
      context,
      message: controller.errorMessage ?? 'No se pudo guardar',
    );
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
        // Fix: en iOS describe el fondo; dark → hora/batería en blanco.
        statusBarBrightness: Brightness.dark,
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
              child: NoconformidadesLista(
                controller: controller,
                novedadesController: novedadesController,
                iconBg: _iconBg,
                cardBorder: _cardBorder,
                cardRadius: _cardRadius,
              ),
            ),
          ],
        ),
        // Fix: FAB + encima del escáner; abre modal de OPs sin quitar el flujo QR.
        floatingActionButton: Column(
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
                  child: Icon(Icons.add, size: 28, color: AppColors.textWhite),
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
}
