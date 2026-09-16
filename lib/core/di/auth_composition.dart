import 'package:skala/application/auth/cerrar_sesion.dart';
import 'package:skala/application/auth/iniciar_sesion.dart';
import 'package:skala/application/auth/obtener_sesion_guardada.dart';
import 'package:skala/application/auth/restaurar_sesion.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/domain/entities/sesion.dart';
import 'package:skala/presentation/controller/login_controller.dart';

LoginController createLoginController() {
  // Fix: datasource remoto + reutilizar token vigente vía sesión guardada.
  final iniciarSesion = IniciarSesionUseCase(authRepository);
  final obtenerSesion = ObtenerSesionGuardadaUseCase(sesionLocalRepository);
  return LoginController(iniciarSesion, obtenerSesion, authSessionStore);
}

// Fix: logout también limpia cache local (SQLite + memoria) para no filtrar
// datos del usuario anterior a otro que inicie sesión en el mismo dispositivo.
// La cola de sync pendiente (pendingSyncRepository) no se toca aquí a propósito:
// borrarla perdería trabajo offline del usuario que aún no se sincronizó.
Future<void> Function() createCerrarSesionUseCase() {
  final cerrarSesion = CerrarSesionUseCase(authRepository);
  return () async {
    await cerrarSesion();
    await appDatabase.limpiarTodo();
    remisionDetalleFetchCache.clear();
  };
}

RestaurarSesionUseCase createRestaurarSesionUseCase() =>
    RestaurarSesionUseCase(authRepository);

// Fix: expone la sesión (rol, identificación) a presentation sin instanciar datasources.
Sesion? sesionActual() => authSessionStore.sesion;
