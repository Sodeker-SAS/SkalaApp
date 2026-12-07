import 'package:material_ui/material_ui.dart';

// Fix: observer global de rutas; avisa a una pantalla cuando vuelve a quedar
// visible porque se cerró la que tenía encima (didPopNext).
final appRouteObserver = RouteObserver<ModalRoute<void>>();
