import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:go_router/go_router.dart';
import 'package:skala/app/app_routes.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/notificaciones_composition.dart';
import 'package:skala/core/di/push_composition.dart';
import 'package:skala/domain/entities/push_opened_event.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/fecha_qx_date_picker_theme.dart';
import 'package:skala/presentation/theme/no_stretch_scroll_behavior.dart';
import 'package:skala/presentation/utils/app_lifecycle_sync_observer.dart';
import 'package:skala/presentation/utils/app_route_observer.dart';
import 'package:skala/presentation/utils/open_remision_from_notification.dart';
import 'package:skala/presentation/utils/visible_route_path.dart';
import 'package:skala/presentation/widgets/connectivity_status_overlay.dart';
import 'package:skala/presentation/widgets/sync_banner.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  GoRouter? _router;
  late final AppLifecycleSyncObserver _lifecycleObserver;
  StreamSubscription<PushOpenedEvent>? _pushOpenedSub;
  Map<String, dynamic>? _pushDataPendiente;

  @override
  void initState() {
    super.initState();
    _lifecycleObserver = AppLifecycleSyncObserver(
      onResumed: () async {
        // Fix: al volver del segundo plano, traer las push guardadas por el nativo.
        unawaited(notificacionesController.load());
        SyncBannerController.instance.mostrarSincronizando();
        final flushed = await flushPendingSyncNow();
        SyncBannerController.instance.ocultar();
        return flushed;
      },
    );
    WidgetsBinding.instance.addObserver(_lifecycleObserver);
    _pushOpenedSub = pushOpenedStream().listen(_onPushOpened);
    _bootstrapSesion();
  }

  void _onPushOpened(PushOpenedEvent event) {
    final router = _router;
    if (router == null) {
      _pushDataPendiente = event.data;
      return;
    }
    _openRemisionFromPush(router, event.data);
  }

  // Fix: misma búsqueda que la lista de notificaciones (obra y fecha reales).
  void _openRemisionFromPush(GoRouter router, Map<String, dynamic> data) {
    unawaited(
      openRemisionFromNotification(
        router: router,
        data: data,
        loadingContext: router.routerDelegate.navigatorKey.currentContext,
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(_lifecycleObserver);
    _pushOpenedSub?.cancel();
    super.dispose();
  }

  Future<void> _bootstrapSesion() async {
    await startAppConnectivity();
    final sesion = await createRestaurarSesionUseCase()();
    if (sesion != null) {
      // Fix: vincular OneSignal en segundo plano; si el SDK no responde, el
      // arranque se quedaba en la pantalla de carga.
      unawaited(createLinkPushUserUseCase()(sesion));
    }
    // Fix: después de restaurar la sesión, para guardar en la bandeja del usuario.
    await startNotificationInbox();
    if (!mounted) return;
    setState(() {
      _router = _createRouter(
        initialLocation: sesion != null ? '/menu' : '/login',
      );
    });
    final pendiente = _pushDataPendiente;
    if (pendiente != null) {
      _pushDataPendiente = null;
      // Fix: esperar al primer frame del router para poder mostrar el loading.
      final router = _router!;
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _openRemisionFromPush(router, pendiente),
      );
    }
  }

  GoRouter _createRouter({required String initialLocation}) {
    return GoRouter(
      initialLocation: initialLocation,
      // Fix: permite a pantallas (p. ej. tab Instalar) refrescar al volver.
      observers: [appRouteObserver],
      // Fix: renovar token vencido al entrar a cualquier pantalla; evita 401
      // silenciosos en POST (firma/recepción) que solo se resolvían al reintentar.
      redirect: (context, state) async {
        await ensureRemoteSession.ensureVigenteIfNeeded();
        // Fix: antes solo se decidía sesión sí/no en el arranque frío; tras
        // cerrar sesión seguía siendo posible navegar a rutas privadas.
        final haySesion = authSessionStore.hasSesion;
        final enLogin = state.matchedLocation == '/login';
        if (!haySesion && !enLogin) return '/login';
        if (haySesion && enLogin) return '/menu';
        return null;
      },
      routes: buildAppRoutes(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final router = _router;
    if (router == null) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        scrollBehavior: NoStretchScrollBehavior(),
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      // Sin estiramiento de Android 12+ al llegar al borde de las listas.
      scrollBehavior: const NoStretchScrollBehavior(),
      builder: (context, child) => SyncBanner(
        // Fix: escucha la navegación para ocultar la campana en /login.
        child: ListenableBuilder(
          listenable: router.routerDelegate,

          builder: (context, _) {
            // Fix: ruta visible (incluye las abiertas con push); antes la
            // campana seguía activa dentro de la lista.
            final path = visibleRoutePath(router);
            return ConnectivityStatusOverlay(
              // Fix: sin campana (ni toque) en login y en la propia lista.
              // Mientras el redirect async no termina la ruta está vacía
              // (pantalla negra); sin esa guarda la campana aparecía un
              // instante antes del login.
              showNotificationBell:
                  path.isNotEmpty &&
                  path != '/login' &&
                  path != '/lista_notificaciones',
              // Fix: no apilar la lista si ya está abierta.
              onTap: path == '/lista_notificaciones'
                  ? null
                  : () => router.push('/lista_notificaciones'),
              child: child ?? const SizedBox.shrink(),
            );
          },
        ),
      ),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        datePickerTheme: buildFechaQxDatePickerTheme(),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es', '')],
      locale: const Locale('es'),
    );
  }
}
