import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/pieza_obra.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';
import 'package:skala/presentation/page/widget/recibir_etiqueta/recibir_etiqueta_page.dart';
import 'package:skala/presentation/page/widget/scaner/scaner_scaffold.dart';
import 'package:skala/presentation/utils/accion_escaneo.dart';
import 'package:skala/presentation/utils/etiqueta_estructura_mapper.dart';
import 'package:skala/presentation/utils/remision_from_etiqueta.dart';
import 'package:skala/presentation/widgets/app_alert_dialog.dart';
import 'package:skala/presentation/widgets/opciones_escaneo_sheet.dart';
import 'package:flutter/services.dart';

class ScanerScope extends StatefulWidget {
  const ScanerScope({
    super.key,
    this.soloDevolverCodigo = false,
    this.accionPreseleccionada,
  });
  final bool soloDevolverCodigo;
  final AccionEscaneo? accionPreseleccionada;

  @override
  State<ScanerScope> createState() => _ScanerScopeState();
}

class _ScanerScopeState extends State<ScanerScope> {
  late final ScanerController _controller = createScanerController();

  static const _orientacionesEscanner = [DeviceOrientation.portraitUp];

  static const _orientacionesRestoApp = [
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ];

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations(_orientacionesEscanner);
  }

  @override
  void dispose() {
    SystemChrome.setPreferredOrientations(_orientacionesRestoApp);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScanerPage(
      controller: _controller,
      soloDevolverCodigo: widget.soloDevolverCodigo,
      accionPreseleccionada: widget.accionPreseleccionada,
    );
  }
}

class ScanerPage extends StatefulWidget {
  const ScanerPage({
    super.key,
    required this.controller,
    this.soloDevolverCodigo = false,
    this.accionPreseleccionada,
  });

  final ScanerController controller;
  final bool soloDevolverCodigo;
  final AccionEscaneo? accionPreseleccionada;

  @override
  State<ScanerPage> createState() => _ScanerPageState();
}

class _ScanerPageState extends State<ScanerPage> {
  ScanerController get _controller => widget.controller;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (!mounted) return;

    if (widget.soloDevolverCodigo) return;

    if (_controller.errorMessage != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(_controller.errorMessage!)));
      _controller.clearResultado();
      _controller.resetProcessing();
      _controller.scannerController.start();
      return;
    }

    final etiqueta = _controller.etiquetaEncontrada;
    if (etiqueta != null) {
      // Fix: la pieza (/api/v1/piezas) se lee antes de limpiar el resultado.
      final scan = _ScanResult(
        etiqueta: etiqueta,
        piece: _controller.piezaEncontrada,
        pieceError: _controller.pieceErrorMessage,
      );
      _controller.clearResultado();
      _controller.resetProcessing();
      final accion = widget.accionPreseleccionada;
      if (accion != null) {
        _navegarSegunAccion(accion == AccionEscaneo.recibir, scan);
      } else {
        unawaited(_mostrarOpciones(scan));
      }
    }
  }

  Future<void> _mostrarOpciones(_ScanResult scan) async {
    final recibir = await showModalBottomSheet<bool>(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) => OpcionesEscaneoSheet(
        onRecibir: () => Navigator.of(sheetContext).pop(true),
        onInstalar: () => Navigator.of(sheetContext).pop(false),
      ),
    );
    if (!mounted) return;

    if (recibir == null) {
      _controller.scannerController.start();
      return;
    }

    _navegarSegunAccion(recibir, scan);
  }

  void _navegarSegunAccion(bool recibir, _ScanResult scan) {
    final etiqueta = scan.etiqueta;
    if (!recibir) {
      context.pushReplacement(
        '/instalar',
        extra: estructuraDesdeEtiqueta(etiqueta),
      );
      return;
    }
    // Fix: Recibir necesita la pieza de /api/v1/piezas (solo en línea).
    final piece = scan.piece;
    if (piece == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            scan.pieceError ?? 'No se pudo consultar la pieza escaneada',
          ),
        ),
      );
      _controller.scannerController.start();
      return;
    }
    // Fix: "ya recibida" según estado_recibe_obra (antes cantidad_recibida).
    if (piece.isReceivedAtSite) {
      unawaited(_avisarYaRecibida(etiqueta, piece));
      return;
    }
    context.pushReplacement(
      '/recibir_etiqueta',
      extra: RecibirEtiquetaRouteArgs(etiqueta: etiqueta, piece: piece),
    );
  }

  // Fix: pieza ya recibida en obra → avisar y abrir el detalle de su remisión.
  Future<void> _avisarYaRecibida(Etiqueta etiqueta, PiezaObra piece) async {
    await AppAlertDialog.showMensaje(
      context: context,
      titulo: 'Pieza ya recibida',
      mensaje:
          'La pieza ${piece.piece}/${piece.totalPieces} de la OP '
          '${piece.productionOrder} ya fue recibida en obra.',
      botonTexto: 'OK',
    );
    if (!mounted) return;
    context.pushReplacement(
      '/info_estructura',
      extra: remisionFromEtiqueta(etiqueta),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScanerScaffold(
      controller: _controller,
      soloDevolverCodigo: widget.soloDevolverCodigo,
      accionPreseleccionada: widget.accionPreseleccionada,
    );
  }
}

// Fix: etiqueta + pieza consultada al escanear (la pieza puede faltar si no
// hubo conexión o no está en la remisión; solo bloquea "Recibir").
class _ScanResult {
  const _ScanResult({required this.etiqueta, this.piece, this.pieceError});

  final Etiqueta etiqueta;
  final PiezaObra? piece;
  final String? pieceError;
}
