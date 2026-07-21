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
import 'package:skala/presentation/utils/fecha_format_utils.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';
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
                _ProgresoBtn(controller: controller),
                const SizedBox(height: 10),
                if (controller.cargandoInicial)
                  const Padding(
                    padding: EdgeInsets.all(24),
                    child: CircularProgressIndicator(),
                  )
                else ...[
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 10,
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
                            const SizedBox(height: 5),
                            mostrarRecordatorioInstalacion(porcentaje)
                                ? Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
                                        children: [
                                          Icon(
                                            iconoAdvertenciaInstalacion(
                                                  porcentaje,
                                                )
                                                ? Icons.warning
                                                : Icons.info,
                                            color: colorBadgePorcentaje(
                                              porcentaje,
                                            ),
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
                                                    fontSize:
                                                        14 * context.fontScale,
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
                                  )
                                : Padding(
                                    padding: const EdgeInsets.only(top: 5),
                                    child: SizedBox(
                                      width: double.infinity,
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.start,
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
                                                    fontSize:
                                                        14 * context.fontScale,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                SizedBox(height: 3),
                                                Text(
                                                  'La instalación ha calcanzado el 100%.',
                                                  style: TextStyle(
                                                    fontSize:
                                                        12 * context.fontScale,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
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
    final dividerColor = AppColors.primary.withValues(alpha: 0.08);

    return Padding(
      padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.background,
          borderRadius: AppBorderRadius.circular,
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
                      /*_EstructuraPanelDivider(color: dividerColor),
                      _EstructuraPanelDivider(color: dividerColor),
                      Expanded(
                        child: _EstructuraEspecificacionColumna(
                          icon: Icons.window_rounded,
                          label: 'Venta',
                          value: estructura.vidrio.toUpperCase(),
                        ),
                      ),*/
                    ],
                  ),
                ),
              ),
              Divider(height: 1, thickness: 1, color: dividerColor),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 0),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    //color: AppColors.primary.withValues(alpha: 0.05),
                    borderRadius: AppBorderRadius.circular,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 28,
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
                                Icons.window,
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
                                    'Vidrio',
                                    style: TextStyle(
                                      fontSize: 12 * fontScale,
                                      fontWeight: FontWeight.bold,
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
                        Divider(height: 10, thickness: 1, color: dividerColor),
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
                                      fontSize: 12 * fontScale,
                                      fontWeight: FontWeight.bold,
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
              fontSize: 12 * fontScale,
              color: AppColors.text2,
              fontWeight: FontWeight.bold,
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

// Refactor: pasos de instalación duplicados → lista + fila reutilizable con
// conector vertical entre iconos (timeline). Solo UI; sin lógica de negocio.
class _ProgresoPaso {
  const _ProgresoPaso({required this.icon, required this.titulo});

  final IconData icon;
  final String titulo;
}

class _ProgresoBtn extends StatelessWidget {
  const _ProgresoBtn({required this.controller});

  final InstalarController controller;

  static const _pasos = <_ProgresoPaso>[
    _ProgresoPaso(icon: Icons.hardware, titulo: 'Anclaje'),
    _ProgresoPaso(icon: Icons.view_in_ar, titulo: 'Aluminio'),
    _ProgresoPaso(icon: Icons.window, titulo: 'Vidrio'),
    _ProgresoPaso(icon: Icons.water_drop, titulo: 'Sellos'),
    _ProgresoPaso(icon: Icons.local_shipping, titulo: 'Entrega'),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.only(left: 28, right: 28, bottom: 16, top: 16),
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.background,
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.08),
          width: 1,
        ),
      ),
      child: Column(
        children: [
          for (var i = 0; i < _pasos.length; i++)
            _ProgresoPasoTile(
              paso: _pasos[i],
              showConnector: i < _pasos.length - 1,
              // Fix: UI solo consulta estado; la regla vive en domian vía controller.
              enabled: controller.puedeRegistrarPaso(i),
              completed: controller.pasoCompletado(i),
              fechaRegistro: controller.fechaRegistroPaso(i),
              onRegistrar: () => controller.registrarPaso(i),
            ),
        ],
      ),
    );
  }
}

class _ProgresoPasoTile extends StatelessWidget {
  const _ProgresoPasoTile({
    required this.paso,
    required this.showConnector,
    required this.enabled,
    required this.completed,
    required this.fechaRegistro,
    required this.onRegistrar,
  });

  final _ProgresoPaso paso;
  final bool showConnector;
  final bool enabled;
  final bool completed;
  final DateTime? fechaRegistro;
  final VoidCallback onRegistrar;

  static const double _iconSize = 38;
  // Fix: longitud del conector vertical (estilo Despachos).
  static const double _connectorHeight = 32;

  @override
  Widget build(BuildContext context) {
    // Fix: la línea iba debajo de toda la Row; con botón (~48px) quedaba un hueco
    // bajo el icono (38px) que desaparecía al mostrar OK. Icono+conector en la
    // misma columna izquierda → la línea siempre pega al icono.
    const pendingGrey = Color(0xFFC5C8D0);
    const actionWidth = 120.0;
    final connectorColor = completed ? AppColors.primary : pendingGrey;
    final iconBg = completed ? AppColors.primary : AppColors.background;
    final iconColor = completed ? AppColors.text3 : pendingGrey;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: _iconSize,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: _iconSize,
                height: _iconSize,
                decoration: BoxDecoration(
                  borderRadius: AppBorderRadius.circular,
                  color: iconBg,
                  border: completed
                      ? null
                      : Border.all(color: pendingGrey, width: 1.5),
                ),
                child: Icon(paso.icon, size: 25, color: iconColor),
              ),
              if (showConnector)
                SizedBox(
                  width: _iconSize,
                  height: _connectorHeight,
                  child: Center(
                    child: Container(
                      width: 3,
                      height: _connectorHeight,
                      color: connectorColor,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          // Fix: título/fecha centrados verticalmente respecto al icono (38px).
          child: SizedBox(
            height: _iconSize,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  paso.titulo,
                  style: TextStyle(
                    fontSize: 14 * context.fontScale,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text1,
                    height: 1.2,
                  ),
                ),
                if (fechaRegistro != null)
                  Text(
                    formatearFechaHoraInstalacion(fechaRegistro!),
                    style: TextStyle(
                      fontSize: 12 * context.fontScale,
                      color: AppColors.text2,
                      height: 1.2,
                    ),
                  ),
              ],
            ),
          ),
        ),
        SizedBox(
          width: actionWidth,
          height: _iconSize,
          child: completed
              ? Center(
                  child: Text(
                    'OK',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14 * context.fontScale,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                )
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.text3,
                    disabledBackgroundColor: pendingGrey,
                    disabledForegroundColor: AppColors.text3,
                    minimumSize: const Size(actionWidth, _iconSize),
                    maximumSize: const Size(actionWidth, _iconSize),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(
                      borderRadius: AppBorderRadius.circular,
                    ),
                  ),
                  onPressed: enabled ? onRegistrar : null,
                  child: const Text('Registrar'),
                ),
        ),
      ],
    );
  }
}
