import 'package:skala/domain/entities/obra.dart';

/// Pantalla intermedia (ruta + extra) bajo la pantalla de destino.
typedef BackStackEntry = ({String location, Object? extra});

/// Pestaña con la que se abre la obra en la pila reconstruida.
enum ObraTab { recibir, instalar }

/// Fix: al abrir una remisión o pieza desde una notificación o el escáner,
/// "atrás" debe seguir la navegación normal y no saltar al menú:
/// - conductor: Menú → Mis remisiones → destino.
/// - demás roles: Menú → Obras → Obra (pestaña [tab]) → destino.
/// Sin obra (no ubicada) se omite la pantalla de la obra.
List<BackStackEntry> remisionBackStack({
  required bool isDriver,
  Obra? obra,
  ObraTab tab = ObraTab.recibir,
}) {
  if (isDriver) return const [(location: '/mis_remisiones', extra: null)];
  return [
    (location: '/listado_obras', extra: null),
    if (obra != null)
      (
        location: tab == ObraTab.instalar
            ? '/tab_list_obras?tab=instalar'
            : '/tab_list_obras',
        extra: obra,
      ),
  ];
}
