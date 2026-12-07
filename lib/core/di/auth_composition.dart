import 'package:skala/application/auth/cerrar_sesion.dart';
import 'package:skala/application/auth/iniciar_sesion.dart';
import 'package:skala/application/auth/obtener_sesion_guardada.dart';
import 'package:skala/application/auth/restaurar_sesion.dart';
import 'package:skala/application/auth/reutilizar_sesion_vigente.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/network_composition.dart';
import 'package:skala/core/di/push_composition.dart';
import 'package:skala/data/auth/datasources/reinstall_session_cleaner.dart';
import 'package:skala/data/local/local_user_data_cleaner.dart';
import 'package:skala/domain/entities/sesion.dart';
import 'package:skala/presentation/controller/login_controller.dart';

LoginController createLoginController() {
  final iniciarSesion = IniciarSesionUseCase(authRepository);
  final reuseValidSession = ReutilizarSesionVigenteUseCase(
    ObtenerSesionGuardadaUseCase(sesionLocalRepository),
    authSessionStore,
  );
  final linkPushUser = createLinkPushUserUseCase();
  return LoginController(iniciarSesion, reuseValidSession, linkPushUser);
}

Future<void> Function() createCerrarSesionUseCase() {
  final cerrarSesion = CerrarSesionUseCase(
    authRepository,
    pendingSyncRepository,
  );
  final unlinkPushUser = createUnlinkPushUserUseCase();
  return () async {
    await cerrarSesion();
    await unlinkPushUser();
    await appDatabase.limpiarTodo();
    await LocalUserDataCleaner().clear();
    remisionDetalleFetchCache.clear();
  };
}

// Fix: borra la sesión heredada del Keychain cuando la app se reinstala.
Future<void> clearSessionIfReinstalled() =>
    ReinstallSessionCleaner(sesionLocalRepository).run();

RestaurarSesionUseCase createRestaurarSesionUseCase() =>
    RestaurarSesionUseCase(authRepository);

// Fix: expone la sesión (rol, identificación) a presentation sin instanciar datasources.
Sesion? sesionActual() => authSessionStore.sesion;
