import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/presentation/controller/scaner_controller.dart';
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
      _controller.clearResultado();
      _controller.resetProcessing();
      final accion = widget.accionPreseleccionada;
      if (accion != null) {
        _navegarSegunAccion(accion == AccionEscaneo.recibir, etiqueta);
      } else {
        unawaited(_mostrarOpciones(etiqueta));
      }
    }
  }

  Future<void> _mostrarOpciones(Etiqueta etiqueta) async {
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

    _navegarSegunAccion(recibir, etiqueta);
  }

  void _navegarSegunAccion(bool recibir, Etiqueta etiqueta) {
    if (recibir && etiqueta.isReceived) {
      unawaited(_avisarYaRecibida(etiqueta));
      return;
    }
    if (recibir) {
      context.pushReplacement('/recibir_etiqueta', extra: etiqueta);
    } else {
      context.pushReplacement(
        '/instalar',
        extra: estructuraDesdeEtiqueta(etiqueta),
      );
    }
  }

  // Fix: etiqueta ya recibida → avisar y abrir el detalle de su remisión.
  Future<void> _avisarYaRecibida(Etiqueta etiqueta) async {
    await AppAlertDialog.showMensaje(
      context: context,
      titulo: 'Etiqueta ya recibida',
      mensaje:
          'A esta etiqueta ya se le registró la cantidad recibida '
          '(${etiqueta.cantidadRecibida ?? 0} de ${etiqueta.cantidad}).',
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
