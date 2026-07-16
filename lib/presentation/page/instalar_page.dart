import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/listado_estructuras.dart';
import 'package:skala/presentation/controller/instalar_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';
import 'package:skala/presentation/widgets/porcentaje_avance_ring.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

const double _anchuraBarra = 20;

// Fix: Scope cablea InstalarController; la page ya no gestiona % con setState local.
class InstalarScope extends StatefulWidget {
  const InstalarScope({super.key, required this.estructura});

  final ListadoEstructuras estructura;

  @override
  State<InstalarScope> createState() => _InstalarScopeState();
}

class _InstalarScopeState extends State<InstalarScope> {
  late final InstalarController _controller = createInstalarController(
    obra: widget.estructura.referencia,
    porcentajeInicial: widget.estructura.porcentajeInstalacion,
  );

  @override
  void initState() {
    super.initState();
    _controller.cargarProgreso();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return InstalarPage(estructura: widget.estructura, controller: _controller);
  }
}

class InstalarPage extends StatelessWidget {
  // Fix: la ruta /instalar recibe la estructura seleccionada vía state.extra.
  const InstalarPage({
    super.key,
    required this.estructura,
    required this.controller,
  });

  final ListadoEstructuras estructura;
  final InstalarController controller;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.remisionBodyBackground,
        // Fix: el Stack se encogía al header (único hijo no posicionado), así que el
        // `bottom: 0` del Positioned quedaba a ~35px y recortaba la tarjeta. El Column
        // con Spacer estira el Stack a pantalla completa; el SingleChildScrollView deja
        // ver toda la tarjeta con scroll. La tarjeta va encima del header (solape).
        body: Stack(
          clipBehavior: Clip.none,
          children: [
            Column(
              children: [
                RemisionHeader(
                  height: headerTotal,
                  onBack: () => context.pop(),
                  backgroundAsset: 'assets/icons/oficina.png',
                  backgroundImageHeight: 160,
                  title: estructura.referencia.toUpperCase(),
                  subtitle: estructura.ubicacion,
                  compactTypography: true,
                ),
                const Spacer(),
              ],
            ),
            Positioned(
              top: headerTotal - remisionSearchCardOverlap,
              left: 10,
              right: 10,
              bottom: 0,
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 20),
                child: _InformacionInstalacionCard(
                  estructura: estructura,
                  controller: controller,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InformacionInstalacionCard extends StatelessWidget {
  // Refactor: % y guardado viven en InstalarController (use cases), no en setState.
  const _InformacionInstalacionCard({
    required this.estructura,
    required this.controller,
  });

  final ListadoEstructuras estructura;
  final InstalarController controller;

  // Fix: tras confirmar, persiste vía GuardarInstalacionUseCase; muestra error si falla.
  Future<void> _confirmarGuardado(BuildContext context) async {
    final confirmado = await AppAlertDialog.showConfirmacion(
      context: context,
      titulo: '¿Guardar instalación?',
      mensaje: '¿Desea guardar la instalación?',
      cancelarTexto: 'Cancelar',
      confirmarTexto: 'Guardar',
      iconAsset: 'assets/icons/alerta.svg',
    );
    if (!context.mounted || confirmado != true) return;

    final ok = await controller.guardarInstalacion();
    if (!context.mounted) return;
    if (!ok) {
      final error = controller.errorMessage;
      if (error != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error)));
      }
      return;
    }
    /*ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Instalación guardada')));*/
    context.go('/listado_estructura');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final porcentaje = controller.porcentaje;
        final busy = controller.busy || controller.cargandoInicial;

        return Center(
          child: Card(
            color: AppColors.background,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                _EstructuraEspecificacionesPanel(estructura: estructura),
                const SizedBox(height: 20),
                if (controller.cargandoInicial)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: busy || !controller.puedeDisminuir
                              ? null
                              : controller.disminuirPorcentaje,
                          icon: Icon(Icons.remove),
                          style: IconButton.styleFrom(
                            foregroundColor: AppColors.text3,
                            backgroundColor: AppColors.danger,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppBorderRadius.circular,
                            ),
                          ),
                          iconSize: 40,
                        ),
                        // Refactor: anillo circular con avance real en lugar de contenedores estáticos.
                        PorcentajeAvanceRing(porcentaje: porcentaje),
                        IconButton(
                          onPressed: busy || !controller.puedeAumentar
                              ? null
                              : controller.aumentarPorcentaje,
                          icon: Icon(Icons.add),
                          style: IconButton.styleFrom(
                            foregroundColor: AppColors.text3,
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: AppBorderRadius.circular,
                            ),
                          ),
                          iconSize: 40,
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 40,
                      left: 20,
                      right: 20,
                      bottom: 20,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorBadgePorcentaje(
                          porcentaje,
                        ).withValues(alpha: 0.2),
                        borderRadius: AppBorderRadius.circular,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.only(
                          top: 10,
                          bottom: 10,
                          left: 20,
                          right: 20,
                        ),
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.flag,
                                      color: colorBadgePorcentaje(porcentaje),
                                      size: 30,
                                    ),
                                    SizedBox(width: 10),
                                    Text(
                                      'Progreso de la instalación',
                                      style: TextStyle(
                                        fontSize: 14 * context.fontScale,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            _buildPorcentajeBar(porcentaje),
                          ],
                        ),
                      ),
                    ),
                  ),
                  mostrarRecordatorioInstalacion(porcentaje)
                      ? Padding(
                          padding: const EdgeInsets.only(
                            left: 20,
                            right: 20,
                            bottom: 20,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: colorBadgePorcentaje(
                                porcentaje,
                              ).withValues(alpha: 0.2),
                              borderRadius: AppBorderRadius.circular,
                            ),
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: 10,
                                bottom: 10,
                                left: 20,
                                right: 20,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    iconoAdvertenciaInstalacion(porcentaje)
                                        ? Icons.warning
                                        : Icons.info,
                                    color: colorBadgePorcentaje(porcentaje),
                                    size: 30,
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Recuerda',
                                          style: TextStyle(
                                            fontSize: 14 * context.fontScale,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        Text(
                                          'Guarda el progreso con frecuencia para mantener tu instalación al actualizada.',
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.only(
                            left: 20,
                            right: 20,
                            bottom: 20,
                          ),
                          child: Container(
                            height: 85,
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.2),
                              borderRadius: AppBorderRadius.circular,
                            ),
                            width: double.infinity,
                            child: Padding(
                              padding: const EdgeInsets.only(
                                top: 10,
                                bottom: 10,
                                left: 20,
                                right: 20,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.check_circle,
                                    color: AppColors.success,
                                    size: 30,
                                  ),
                                  SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'Instalación completada',
                                          style: TextStyle(
                                            fontSize: 14 * context.fontScale,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        SizedBox(height: 8),
                                        Text(
                                          'La instalación ha calcanzado el 100%.',
                                          style: TextStyle(
                                            fontSize: 12 * context.fontScale,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 60,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.text3,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppBorderRadius.circular,
                          ),
                        ),
                        onPressed: busy
                            ? null
                            : () => _confirmarGuardado(context),
                        child: busy
                            ? const SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : Text(
                                'GUARDAR',
                                style: TextStyle(
                                  fontSize: 16 * context.fontScale,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Refactor: panel de especificaciones (Alto / Vidrio / Ancho + Color) con jerarquía visual mejorada.
class _EstructuraEspecificacionesPanel extends StatelessWidget {
  const _EstructuraEspecificacionesPanel({required this.estructura});

  final ListadoEstructuras estructura;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    final borderColor = AppColors.primary.withValues(alpha: 0.12);
    final dividerColor = AppColors.primary.withValues(alpha: 0.08);

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppBorderRadius.circular,
          border: Border.all(color: borderColor),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withValues(alpha: 0.07),
              blurRadius: 22,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: AppBorderRadius.circular,
          child: Column(
            children: [
              ColoredBox(
                color: AppColors.background,
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: _EstructuraEspecificacionColumna(
                          icon: Icons.height_rounded,
                          label: 'Alto',
                          value: estructura.alto.toStringAsFixed(2),
                          unit: 'm',
                        ),
                      ),
                      _EstructuraPanelDivider(color: dividerColor),

                      _EstructuraPanelDivider(color: dividerColor),
                      Expanded(
                        child: _EstructuraEspecificacionColumna(
                          icon: Icons.swap_horiz_rounded,
                          label: 'Ancho',
                          value: estructura.ancho.toStringAsFixed(2),
                          unit: 'm',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 14),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    //color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: AppBorderRadius.circular,
                    border: Border.all(
                      color: AppColors.primary.withValues(alpha: 0.1),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary.withValues(alpha: 0.14),
                                    AppColors.secondary.withValues(alpha: 0.1),
                                  ],
                                ),
                                borderRadius: AppBorderRadius.circular,
                              ),
                              child: Icon(
                                Icons.window_rounded,
                                size: 20,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Vidrio',
                                    style: TextStyle(
                                      fontSize: 11 * fontScale,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.text2,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    estructura.vidrio.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 14 * fontScale,
                                      fontWeight: FontWeight.bold,

                                      height: 1.35,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Divider(color: dividerColor),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 38,
                              height: 38,
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    AppColors.primary.withValues(alpha: 0.14),
                                    AppColors.secondary.withValues(alpha: 0.1),
                                  ],
                                ),
                                borderRadius: AppBorderRadius.circular,
                              ),
                              child: Icon(
                                Icons.palette_outlined,
                                size: 25,
                                color: AppColors.primary,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Color y acabado',
                                    style: TextStyle(
                                      fontSize: 11 * fontScale,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.text2,
                                      letterSpacing: 0.6,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    estructura.color.toUpperCase(),
                                    style: TextStyle(
                                      fontSize: 14 * fontScale,
                                      fontWeight: FontWeight.bold,

                                      height: 1.35,
                                      letterSpacing: 0.2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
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

class _EstructuraPanelDivider extends StatelessWidget {
  const _EstructuraPanelDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: VerticalDivider(width: 1, thickness: 1, color: color),
    );
  }
}

class _EstructuraEspecificacionColumna extends StatelessWidget {
  const _EstructuraEspecificacionColumna({
    required this.icon,
    required this.label,
    required this.value,
    this.unit,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? unit;

  @override
  Widget build(BuildContext context) {
    final fontScale = context.fontScale;
    // Refactor: 'destacada' quedó sin uso al mover Vidrio fuera del panel; se colapsa al estilo base.
    const iconSize = 38.0;
    const iconGlyphSize = 20.0;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: iconSize,
            height: iconSize,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary.withValues(alpha: 0.12),
                  AppColors.primary.withValues(alpha: 0.06),
                ],
              ),
              borderRadius: AppBorderRadius.circular,
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.1),
              ),
            ),
            child: Icon(icon, size: iconGlyphSize, color: AppColors.primary),
          ),
          const SizedBox(height: 8),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10 * fontScale,
              color: AppColors.text2,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 5),
          unit == null
              ? Text(
                  value,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13 * fontScale,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text1,
                    height: 1.2,
                    letterSpacing: 0.2,
                  ),
                )
              : Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: value,
                        style: TextStyle(
                          fontSize: 15 * fontScale,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text1,
                          height: 1.1,
                        ),
                      ),
                      TextSpan(
                        text: ' $unit',
                        style: TextStyle(
                          fontSize: 11 * fontScale,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text2,
                        ),
                      ),
                    ],
                  ),
                  textAlign: TextAlign.center,
                ),
        ],
      ),
    );
  }
}

Widget _buildPorcentajeBar(double porcentaje) {
  final value = porcentaje.clamp(0.0, 1.0);

  return LayoutBuilder(
    builder: (context, constraints) {
      return Stack(
        children: [
          Container(
            height: _anchuraBarra,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.grey.shade200,
              borderRadius: BorderRadius.circular(5),
            ),
          ),
          Container(
            height: _anchuraBarra,
            width: constraints.maxWidth * value,
            decoration: BoxDecoration(
              color: colorBadgePorcentaje(porcentaje),
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ],
      );
    },
  );
}
