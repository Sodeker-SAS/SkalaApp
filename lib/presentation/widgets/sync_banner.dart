import 'package:material_ui/material_ui.dart';

class SyncBannerController {
  SyncBannerController._();
  static final instance = SyncBannerController._();

  final ValueNotifier<int?> pendientesEnCurso = ValueNotifier<int?>(null);

  void mostrarSincronizando() => pendientesEnCurso.value = 0;

  void ocultar() => pendientesEnCurso.value = null;
}

class SyncBanner extends StatelessWidget {
  const SyncBanner({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int?>(
      valueListenable: SyncBannerController.instance.pendientesEnCurso,
      builder: (context, enCurso, _) {
        return Stack(
          children: [
            child,
            if (enCurso != null)
              Positioned(
                top: MediaQuery.of(context).padding.top,
                left: 0,
                right: 0,
                child: Material(
                  color: Colors.black87,
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Sincronizando cambios pendientes...',
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
