import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/app/app_routes.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/notificaciones_composition.dart';
import 'package:skala/core/di/push_composition.dart';
import 'package:skala/domain/entities/push_opened_event.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/fecha_qx_date_picker_theme.dart';
import 'package:skala/presentation/utils/app_lifecycle_sync_observer.dart';
import 'package:skala/presentation/utils/remision_from_push_data.dart';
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
  Remision? _remisionPendiente;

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
    final remision = remisionFromPushData(event.data);
    if (remision == null) return;

    final router = _router;
    if (router == null) {
      _remisionPendiente = remision;
      return;
    }
    router.push('/info_estructura', extra: remision);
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
      await createLinkPushUserUseCase()(sesion); // nuevo
    }
    // Fix: después de restaurar la sesión, para guardar en la bandeja del usuario.
    await startNotificationInbox();
    if (!mounted) return;
    setState(() {
      _router = _createRouter(
        initialLocation: sesion != null ? '/menu' : '/login',
      );
    });
    final pendiente = _remisionPendiente;
    if (pendiente != null) {
      _remisionPendiente = null;
      _router!.push('/info_estructura', extra: pendiente);
    }
  }

  GoRouter _createRouter({required String initialLocation}) {
    return GoRouter(
      initialLocation: initialLocation,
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
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      builder: (context, child) => SyncBanner(
        // Fix: escucha la navegación para ocultar la campana en /login.
        child: ListenableBuilder(
          listenable: router.routerDelegate,

          builder: (context, _) {
            final path = router.routerDelegate.currentConfiguration.uri.path;
            return ConnectivityStatusOverlay(
              showNotificationBell: path != '/login',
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
