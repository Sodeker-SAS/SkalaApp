import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/presentation/controller/instalar_controller.dart';
import 'package:skala/presentation/page/widget/instalar/instalar_informacion_instalacion_card_page.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

class InstalarScope extends StatefulWidget {
  const InstalarScope({super.key, required this.estructura});

  final ListadoEstructuras estructura;

  @override
  State<InstalarScope> createState() => _InstalarScopeState();
}

class _InstalarScopeState extends State<InstalarScope> {
  // Fix: avance por pieza (clave OP-P{pieza}); sin pieza sigue por OP.
  late final InstalarController _controller = createInstalarController(
    obra: widget.estructura.installationKey,
    porcentajeInicial: widget.estructura.porcentajeInstalacion,
    productionOrder: widget.estructura.piece == null
        ? null
        : widget.estructura.referencia,
    piece: widget.estructura.piece,
    remoteStepCodes: widget.estructura.installationSteps,
    installationStatus: widget.estructura.installationStatus,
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
    // Fix: sin esto, el contenido quedaba tapado por la barra de navegación
    // de 3 botones en algunos dispositivos (Positioned llega hasta bottom: 0).
    final safeBottom = MediaQuery.paddingOf(context).bottom;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        // Fix: en iOS describe el fondo; dark → hora/batería en blanco.
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppColors.remisionBodyBackground,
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
                  title: _headerTitle(estructura),
                  // Fix: subtítulo del header con dato API (tipo_etiqueta); mismo estilo 2 líneas.
                  subtitle: estructura.ubicacion?.toUpperCase(),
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
                padding: EdgeInsets.only(bottom: 20 + safeBottom),
                child: InstalarInformacionInstalacionCardPage(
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

// Fix: encabezado "OP · PIEZA n/total" (o "· PIEZA n" sin total); sin pieza,
// solo la OP como antes.
String _headerTitle(ListadoEstructuras estructura) {
  final op = estructura.referencia.toUpperCase();
  final piece = estructura.piece;
  if (piece == null) return op;
  final total = estructura.totalPieces;
  final pieceLabel = total != null && total > 0 ? '$piece/$total' : '$piece';
  return '$op · PIEZA $pieceLabel';
}
