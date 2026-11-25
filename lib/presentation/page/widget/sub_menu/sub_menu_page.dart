import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/presentation/controller/sub_menu_controller.dart';
import 'package:skala/presentation/page/widget/sub_menu/sub_menu_recibe.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/widgets/remision_header.dart';

// Fix: Scope carga el badge y escucha el controller; sin esto badgeRecibe queda en 0 y no redibuja.
class SubMenuScope extends StatefulWidget {
  const SubMenuScope({super.key, required this.obra});
  final Obra obra;

  @override
  State<SubMenuScope> createState() => _SubMenuScopeState();
}

class _SubMenuScopeState extends State<SubMenuScope> {
  late final SubMenuController _controller = createSubMenuController();

  @override
  void initState() {
    super.initState();
    // Fix: badge por contrato (referencia = consecutivo_obra).
    _controller.cargarBadgeRecibe(consecutivoObra: widget.obra.referencia);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return SubMenuPage(obra: widget.obra, controller: _controller);
      },
    );
  }
}

class SubMenuPage extends StatefulWidget {
  const SubMenuPage({super.key, required this.obra, required this.controller});
  final Obra obra;
  final SubMenuController controller;
  @override
  State<SubMenuPage> createState() => _SubMenuPageState();
}

class _SubMenuPageState extends State<SubMenuPage> {
  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final headerTotal = topInset + remisionHeaderHeight;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        // Fix: en iOS describe el fondo; dark → hora/batería en blanco.
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        // Fix: Column en lugar de Stack; el scroll a pantalla completa tapaba el InkWell del atrás en landscape.
        body: Column(
          children: [
            RemisionHeader(
              height: headerTotal,
              backgroundAsset: 'assets/icons/oficina.png',
              backgroundImageHeight: 160,
              onBack: () => context.pop(),
              title: widget.obra.nombreobra,
              subtitle: widget.obra.direccion,
              compactTypography: true,
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    padding: const EdgeInsets.only(
                      left: 16,
                      right: 16,
                      top: 0,
                      bottom: 10,
                    ),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: SubmenuRecibe(
                              color: AppColors.primary,
                              titulo: 'Recibe',
                              imagen: 'assets/icons/icon_recibido.png',
                              descripcion: 'Registra y confirma materiales.',
                              // Fix: valor viene del controller tras cargarBadgeRecibe; 0 no pinta el círculo.
                              badgeCount: widget.controller.badgeRecibe,
                              ontap: () {
                                context.push(
                                  '/listado_remision',
                                  extra: widget.obra,
                                );
                              },
                            ),
                          ),
                          //const SizedBox(height: 20),
                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: SubmenuRecibe(
                              color: AppColors.secondary,
                              titulo: 'Instalar',
                              imagen: 'assets/icons/icon_instalar.png',
                              descripcion:
                                  'Registra la instalación de materiales.',
                              iconScale: 370 / 305,
                              ontap: () {
                                context.push(
                                  '/listado_estructura',
                                  extra: widget.obra,
                                );
                              },
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: SubmenuRecibe(
                              descripcion: 'Seguimiento de la obra',
                              titulo: 'Seguimientos',
                              imagen: 'assets/icons/seguimiento.png',
                              iconScale: 250 / 305,
                              ontap: () {
                                // Fix: pasar obra para cargar remisiones del contrato al adjuntar.
                                context.push(
                                  '/seguimiento',
                                  extra: widget.obra,
                                );
                              },
                              color: AppColors.primary,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(5),
                            child: SubmenuRecibe(
                              descripcion: 'Registra no conformidades',
                              titulo: 'No conformidades',
                              imagen: 'assets/icons/no_conformidad.png',
                              iconScale: 290 / 305,
                              ontap: () {
                                context.push(
                                  '/noconformidades',
                                  extra: widget.obra,
                                );
                              },
                              color: AppColors.danger,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
