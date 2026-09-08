import 'package:flutter/material.dart';
import 'package:skala/domian/entities/detalles_remision/detalles_remision_detalles.dart';
import 'package:skala/presentation/controller/detalles_remision/detalles_remision_detalles_controller.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/busqueda_input_decoration.dart';

class DetallesObservacionesPage extends StatefulWidget {
  const DetallesObservacionesPage({
    super.key,
    required this.detallesController,
    required this.detalles,
  });

  final DetallesRemisionDetallesController detallesController;
  final List<DetallesRemisionDetalles> detalles;

  @override
  State<DetallesObservacionesPage> createState() =>
      DetallesObservacionesPageState();
}

class DetallesObservacionesPageState extends State<DetallesObservacionesPage> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(
      text: widget.detallesController.observaciones,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.detallesController,
      builder: (context, _) {
        // Fix: si RECIBIDO no coincide, observaciones obligatorias antes de mostrar FIRMAR.

        return Padding(
          padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
          child: Column(
            children: [
              TextField(
                controller: _controller,
                minLines: 2,
                maxLines: null,
                onChanged: widget.detallesController.actualizarObservaciones,
                decoration: observacionesInputDecoration(
                  context,
                  labelText: 'OBSERVACIONES',
                  fillColor: AppColors.background,
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }
}
