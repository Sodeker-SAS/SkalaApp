import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:skala/presentation/controller/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/app_text_style.dart';
import 'package:skala/presentation/utils/recibido_estado_color_utils.dart';

const _cantidadHabilitado = true;

class DetallesCatidadRecibidoPage extends StatefulWidget {
  const DetallesCatidadRecibidoPage({
    super.key,
    required this.op,
    required this.cantidad,
    required this.columnaAncho,
    required this.controlAlto,
    required this.fontScale,
    required this.detallesController,
    required this.mostrarRecibido,
    this.expectedQuantity,
  });

  final String op;
  final int cantidad;
  final double columnaAncho;
  final double controlAlto;
  final double fontScale;
  final DetallesRemisionDetallesController detallesController;
  // Fix: columna RECIBIDO (texto + campo) solo para el rol instalador.
  final bool mostrarRecibido;
  // Fix: valor contra el que se valida RECIBIDO y que llena el botón; si es
  // null usa `cantidad` (en piezas el botón muestra total_etiquetas y se espera 1).
  final int? expectedQuantity;

  int get _expected => expectedQuantity ?? cantidad;

  @override
  State<DetallesCatidadRecibidoPage> createState() =>
      _DetallesCatidadRecibidoPageState();
}

class _DetallesCatidadRecibidoPageState
    extends State<DetallesCatidadRecibidoPage> {
  late final TextEditingController _recibidoController;

  @override
  void initState() {
    super.initState();
    _recibidoController = TextEditingController(
      text: widget.detallesController.recibidoDe(widget.op),
    );
    // Fix: fillAll/clearAll actualizan el mapa; sin listener el TextField no refleja el cambio.
    widget.detallesController.addListener(_syncRecibidoFromController);
  }

  @override
  void dispose() {
    widget.detallesController.removeListener(_syncRecibidoFromController);
    _recibidoController.dispose();
    super.dispose();
  }

  void _syncRecibidoFromController() {
    final nextValue = widget.detallesController.recibidoDe(widget.op);
    // Fix: solo si difiere; si no, el cursor saltaría al escribir a mano.
    if (_recibidoController.text != nextValue) {
      _recibidoController.text = nextValue;
    }
  }

  TextStyle get _labelStyle => TextStyle(
    fontSize: AppFontSizes.caption * widget.fontScale - 2,
    fontWeight: FontWeight.bold,
    color: AppColors.textGrey,
  );

  @override
  Widget build(BuildContext context) {
    // Fix: fila de títulos + fila de controles alinea CANTIDAD/RECIBIDO en la misma rejilla.
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            SizedBox(
              width: widget.columnaAncho,
              child: Text(
                'CANTIDAD',
                textAlign: TextAlign.center,
                style: _labelStyle,
              ),
            ),
            if (widget.mostrarRecibido) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: widget.columnaAncho,
                child: Text(
                  'RECIBIDO',
                  textAlign: TextAlign.center,
                  style: _labelStyle,
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            ListenableBuilder(
              listenable: widget.detallesController,
              builder: (context, _) {
                // Fix: sin columna RECIBIDO (conductor/transportador) el botón
                // es solo informativo: color primario fijo y no se oprime.
                final estadoColor = widget.mostrarRecibido
                    ? RecibidoEstadoColorUtils.colorDe(
                        widget.detallesController.estadoRecibido(
                          widget.op,
                          widget._expected,
                        ),
                      )
                    : AppColors.primary;
                return SizedBox(
                  width: widget.columnaAncho,
                  height: widget.controlAlto,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: estadoColor,
                      foregroundColor: AppColors.textWhite,
                      disabledBackgroundColor: estadoColor,
                      disabledForegroundColor: AppColors.textWhite,
                      minimumSize: Size(
                        widget.columnaAncho,
                        widget.controlAlto,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: AppBorderRadius.circular,
                      ),
                    ),
                    onPressed:
                        widget.mostrarRecibido &&
                            _cantidadHabilitado &&
                            !widget.detallesController.recepcionLocked
                        ? () {
                            final value = widget._expected.toString();
                            _recibidoController.text = value;
                            widget.detallesController.actualizarRecibido(
                              widget.op,
                              value,
                            );
                          }
                        : null,
                    child: Text(widget.cantidad.toString()),
                  ),
                );
              },
            ),
            if (widget.mostrarRecibido) ...[
              const SizedBox(width: 8),
              SizedBox(
                width: widget.columnaAncho,
                height: widget.controlAlto,
                child: TextField(
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textAlign: TextAlign.center,
                  controller: _recibidoController,
                  // Fix: recepción locked → no editar RECIBIDO.
                  readOnly: widget.detallesController.recepcionLocked,
                  enabled: true,
                  onChanged: widget.detallesController.recepcionLocked
                      ? null
                      : (value) => widget.detallesController.actualizarRecibido(
                          widget.op,
                          value,
                        ),
                  decoration: const InputDecoration(
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 10,
                    ),
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
