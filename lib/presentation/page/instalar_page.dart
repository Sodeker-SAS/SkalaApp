import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/porcentaje_format_utils.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

const double _anchuraBarra = 20;

class InstalarPage extends StatefulWidget {
  const InstalarPage({super.key});
  @override
  State<InstalarPage> createState() => _InstalarPageState();
}

class _InstalarPageState extends State<InstalarPage> {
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
        body: Stack(
          children: [
            RemisionHeader(
              height: headerTotal,
              onBack: () => context.pop(),
              backgroundAsset: 'assets/icons/oficina.png',
              backgroundImageHeight: 160,
              title: 'INSTALAR',
              compactTypography: true,
            ),
            Center(
              child: SafeArea(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _InformacionInstalacionCard(
                        obra: 'Obra 1',
                        porcentajeInicial: 0.0,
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

class _InformacionInstalacionCard extends StatefulWidget {
  // Refactor: StatefulWidget para que +/- actualicen porcentaje de 10 en 10 con setState.
  const _InformacionInstalacionCard({
    required this.obra,
    this.porcentajeInicial = 0,
  });

  final String obra;
  final double porcentajeInicial;

  @override
  State<_InformacionInstalacionCard> createState() =>
      _InformacionInstalacionCardState();
}

class _InformacionInstalacionCardState
    extends State<_InformacionInstalacionCard> {
  late double _porcentaje;

  @override
  void initState() {
    super.initState();
    _porcentaje = widget.porcentajeInicial.clamp(0.0, 1.0);
  }

  void _aumentarPorcentaje() {
    setState(() => _porcentaje = aumentarPorcentaje(_porcentaje));
  }

  void _disminuirPorcentaje() {
    setState(() => _porcentaje = disminuirPorcentaje(_porcentaje));
  }

  // Fix: import correcto a AppAlertDialog; confirmar antes de guardar instalación.
  Future<void> _confirmarGuardado() async {
    final confirmado = await AppAlertDialog.showConfirmacion(
      context: context,
      titulo: '¿Guardar instalación?',
      mensaje: '¿Desea guardar la instalación?',
      cancelarTexto: 'Cancelar',
      confirmarTexto: 'Guardar',
      iconAsset: 'assets/icons/alerta.svg',
    );
    if (!mounted) return;
    if (confirmado != true) return;
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 130),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Center(
            child: Card(
              color: AppColors.background,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // Fix: Transform.scale no centra solo; Padding + Center como en sub_menu_page.
                  SizedBox(height: 60),
                  Text(
                    'INSTALACION',
                    style: TextStyle(
                      fontSize: 25 * context.fontScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 5),
                  Text(
                    widget.obra,
                    style: TextStyle(
                      fontSize: 20 * context.fontScale,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: 10),
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        IconButton(
                          onPressed: puedeDisminuirPorcentaje(_porcentaje)
                              ? _disminuirPorcentaje
                              : null,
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
                        Container(
                          width: 165,
                          height: 165,
                          decoration: BoxDecoration(
                            color: colorBadgePorcentaje(_porcentaje),
                            borderRadius: BorderRadius.circular(100),
                          ),
                          child: Center(
                            child: Container(
                              width: 150,
                              height: 150,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(100),
                                color: Colors.white,
                              ),
                              child: Center(
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    left: 15,
                                    right: 15,
                                  ),
                                  child: Text(
                                    porcentajeTexto(_porcentaje),
                                    style: TextStyle(
                                      fontSize: 40 * context.fontScale,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: puedeAumentarPorcentaje(_porcentaje)
                              ? _aumentarPorcentaje
                              : null,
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
                      top: 30,
                      left: 20,
                      right: 20,
                      bottom: 40,
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        color: colorBadgePorcentaje(
                          _porcentaje,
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
                                      color: colorBadgePorcentaje(_porcentaje),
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
                                /*Text(
                                  porcentajeTexto(_porcentaje),
                                  style: TextStyle(
                                    fontSize: 14 * context.fontScale,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),*/
                              ],
                            ),
                            _buildPorcentajeBar(_porcentaje),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _porcentaje <= 0.99
                      ? Padding(
                          padding: const EdgeInsets.only(
                            left: 20,
                            right: 20,
                            bottom: 20,
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              color: colorBadgePorcentaje(
                                _porcentaje,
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
                                    _porcentaje <= 0.6
                                        ? Icons.warning
                                        : Icons.info,
                                    color: colorBadgePorcentaje(_porcentaje),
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
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Instalación completada',
                                        style: TextStyle(
                                          fontSize: 14 * context.fontScale,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      Text(
                                        'La instalación ha calcanzado el 100%.',
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),

                  // Fix: _porcentaje es 0.0–1.0; 100% es 1.0, no 100.
                  /*if (_porcentaje <= 0.99)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 20,
                        right: 20,
                        bottom: 20,
                      ),
                      child: Container(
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'INSTALACIÓN COMPLETADA',
                                    style: TextStyle(
                                      fontSize: 14 * context.fontScale,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text('La instalación ha calcanzado el 100%.'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  if (_porcentaje >= 1)
                    Padding(
                      padding: const EdgeInsets.only(
                        left: 20,
                        right: 20,
                        bottom: 20,
                      ),
                      child: Container(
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'INSTALACIÓN COMPLETADA',
                                    style: TextStyle(
                                      fontSize: 14 * context.fontScale,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text('La instalación ha calcanzado el 100%.'),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),*/
                  /*if (_porcentaje < 1)
                    Padding(
                      padding: const EdgeInsets.only(left: 20, right: 20),
                      child: SizedBox(width: double.infinity, height: 79),
                    ),*/
                  Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.text3,
                          shape: RoundedRectangleBorder(
                            borderRadius: AppBorderRadius.circular,
                          ),
                        ),
                        onPressed: _confirmarGuardado,
                        child: Text(
                          'GUARDAR',
                          style: TextStyle(
                            fontSize: 16 * context.fontScale,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),

          Positioned(
            top: -70,
            left: 0,
            right: 0,

            child: SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: Center(
                  child: Container(
                    width: 100,
                    height: 100,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(100),
                      color: AppColors.remisionBodyBackground,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Center(
                        child: Transform.scale(
                          scale: 370 / 305,
                          child: Image.asset(
                            'assets/icons/icon_instalar.png',
                            color: AppColors.text1,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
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
