import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/build_context_extension.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/noconformidad/noconformidad.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/presentation/controller/noconformidades_controller.dart';
import 'package:skala/presentation/theme/app_border_radius.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/estado_color_utils.dart';
import 'package:skala/presentation/utils/estado_noconformidad_ui.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: Scope cablea controller vía DI; la page vacía ya no queda sin capas.
class NoconformidadesScope extends StatefulWidget {
  const NoconformidadesScope({super.key, this.obra});

  final Obra? obra;

  @override
  State<NoconformidadesScope> createState() => _NoconformidadesScopeState();
}

class _NoconformidadesScopeState extends State<NoconformidadesScope> {
  late final NoconformidadesController _controller =
      createNoconformidadesController();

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
    return NoconformidadesPage(controller: _controller, obra: widget.obra);
  }
}

class NoconformidadesPage extends StatelessWidget {
  const NoconformidadesPage({super.key, required this.controller, this.obra});

  final NoconformidadesController controller;
  final Obra? obra;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    final titulo = obra?.obra ?? 'No conformidades';

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            RemisionHeader(
              height: headerTotal,
              onBack: () => context.pop(),
              title: titulo,
              subtitle: 'Registro de no conformidades',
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
        floatingActionButton: SizedBox(
          width: 70,
          height: 70,
          child: IconButton(
            style: IconButton.styleFrom(
              backgroundColor: AppColors.secondary,
              shape: CircleBorder(),
            ),
            onPressed: () async {
              context.push('/scaner');
            },
            icon: Icon(Icons.qr_code_scanner, size: 30, color: AppColors.text3),
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    if (controller.cargando) {
      return const Center(child: CircularProgressIndicator());
    }

    if (controller.errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(
            controller.errorMessage!,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.danger,
              fontSize: 14 * context.fontScale,
            ),
          ),
        ),
      );
    }

    final items = controller.items;
    if (items.isEmpty) {
      return Center(
        child: Text(
          'No hay no conformidades registradas',
          style: TextStyle(
            color: AppColors.text2,
            fontSize: 14 * context.fontScale,
          ),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 24),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) => _NoconformidadTile(item: items[index]),
    );
  }
}

class _NoconformidadTile extends StatelessWidget {
  const _NoconformidadTile({required this.item});

  final Noconformidad item;

  @override
  Widget build(BuildContext context) {
    final colorEstado = EstadoNoconformidadColorUtils.colorDe(item.estado);
    final labelEstado = estadoNoconformidadLabel(item.estado);

    return Material(
      elevation: 1,
      borderRadius: AppBorderRadius.circular,
      color: AppColors.background,
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.referencia.toUpperCase(),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14 * context.fontScale,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colorEstado.withValues(alpha: 0.15),
                    borderRadius: AppBorderRadius.circular,
                  ),
                  child: Text(
                    labelEstado,
                    style: TextStyle(
                      color: colorEstado,
                      fontWeight: FontWeight.bold,
                      fontSize: 11 * context.fontScale,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              item.descripcion,
              style: TextStyle(
                color: AppColors.text2,
                fontSize: 13 * context.fontScale,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'OP ${item.op} · ${item.detalle}',
              style: TextStyle(
                color: AppColors.text2,
                fontSize: 12 * context.fontScale,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
