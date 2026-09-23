import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/core/di/core_singletons_composition.dart';
import 'package:skala/core/di/notificaciones_composition.dart';
import 'package:skala/core/di/push_composition.dart';
import 'package:skala/domain/entities/etiqueta.dart';
import 'package:skala/domain/entities/obra.dart';
import 'package:skala/domain/entities/push_opened_event.dart';
import 'package:skala/domain/entities/remision.dart';
import 'package:skala/presentation/page/widget/lista_notificaciones/lista_notificaciones.dart';
import 'package:skala/presentation/page/widget/tab_obras/tab_obras_page.dart';
import 'package:skala/presentation/utils/accion_escaneo.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_remision_page.dart';
import 'package:skala/presentation/page/firma_page.dart';
import 'package:skala/domain/entities/listado_estructuras.dart';
import 'package:skala/presentation/page/widget/instalar/instalar_page.dart';
import 'package:skala/presentation/page/widget/lista_obras/lista_obras_page.dart';
import 'package:skala/presentation/page/widget/lista_remision/lista_remision_page.dart';
import 'package:skala/presentation/page/widget/recibir_etiqueta/recibir_etiqueta_page.dart';
import 'package:skala/presentation/page/widget/listado_estructura/listado_estructuras.dart'
    hide ListadoEstructuras;
import 'package:skala/presentation/page/widget/login/login_page.dart';
import 'package:skala/presentation/page/widget/menu/menu_scope.dart';
import 'package:skala/domain/entities/noconformidad/noconformidad.dart';
import 'package:skala/presentation/page/widget/no_conformidades/noconformidades_page.dart';
import 'package:skala/presentation/page/widget/registrar_no_conformidades/registrar_noconformidad_page.dart';
import 'package:skala/presentation/page/scaner_page.dart';
import 'package:skala/presentation/page/widget/seguimiento/seguimiento_page.dart';
import 'package:skala/presentation/page/widget/sub_menu/sub_menu_page.dart';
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
      routes: [
        GoRoute(path: '/login', builder: (_, _) => const LoginScope()),
        GoRoute(path: '/menu', builder: (_, _) => const MenuScope()),
        GoRoute(
          path: '/listado_obras',
          builder: (_, _) => const ListaObrasScope(),
        ),
        GoRoute(
          path: '/submennu_obra',
          builder: (context, state) {
            final obra = state.extra as Obra;
            // Fix: Scope llama cargarBadgeRecibe y ListenableBuilder; crear solo el controller deja el badge en 0.
            return SubMenuScope(obra: obra);
          },
        ),
        GoRoute(
          path: '/listado_remision',
          builder: (context, state) {
            final obra = state.extra as Obra;
            return ListadoRemisionScope(obra: obra);
          },
        ),
        GoRoute(
          path: '/mis_remisiones',
          // Fix: rol conductor; lista todas sus remisiones por identificación (sin Obra fija).
          builder: (_, _) => ListadoRemisionScope(
            identificacionConductor: sesionActual()?.identificacion ?? '',
          ),
        ),
        GoRoute(
          path: '/scaner',
          builder: (context, state) {
            // Fix: ?modo=codigo → devolver String al caller (lista NC).
            final soloCodigo = state.uri.queryParameters['modo'] == 'codigo';
            // Fix: accion elegida antes de abrir la cámara (ver menu_page.dart); null = preguntar tras leer el QR.
            final extra = state.extra;
            final accion = extra is AccionEscaneo ? extra : null;
            return ScanerScope(
              soloDevolverCodigo: soloCodigo,
              accionPreseleccionada: accion,
            );
          },
        ),
        GoRoute(
          path: '/recibir_etiqueta',
          builder: (context, state) {
            // Fix: opción "Recibir" tras escanear; requiere la Etiqueta cruda.
            final etiqueta = state.extra;
            if (etiqueta is! Etiqueta) {
              return const Scaffold(
                body: Center(child: Text('Etiqueta no encontrada')),
              );
            }
            return RecibirEtiquetaScope(etiqueta: etiqueta);
          },
        ),
        GoRoute(
          path: '/info_estructura',
          builder: (context, state) {
            // Fix: solo el rol instalador ve RECIBIDO + botón FIRMAR en el tab Detalles.
            final esInstalador =
                sesionActual()?.rol.trim().toLowerCase() == 'instalador';
            final extra = state.extra;
            if (extra is DetalleRemisionRouteArgs) {
              return InfoEstructuraScope(
                remision: extra.remision,
                obra: extra.obra,
                esInstalador: esInstalador,
              );
            }
            // Fix: el escáner y "Mis remisiones" (conductor) envían solo Remision;
            // Obra placeholder con el nombre de la remisión (dirección no viene del backend).
            final remision = extra as Remision;
            return InfoEstructuraScope(
              remision: remision,
              obra: Obra(
                nombreobra: remision.nombreObra,
                fechaCreacion: DateTime.fromMillisecondsSinceEpoch(0),
                direccion: '',
                referencia: '',
                estado: '',
              ),
              esInstalador: esInstalador,
            );
          },
        ),
        GoRoute(
          path: '/firma',
          builder: (context, state) {
            // Fix: el caller envía FirmaRouteArgs (tipo + código de remisión).
            final args = state.extra;
            if (args is! FirmaRouteArgs) {
              throw StateError('Ruta /firma requiere FirmaRouteArgs en extra');
            }
            return FirmaScope(
              tipo: args.tipo,
              codigoRemision: args.codigoRemision,
              observacion: args.observacion,
            );
          },
        ),
        GoRoute(
          path: '/instalar',
          builder: (context, state) {
            // Fix: sin fallback mock; exige ListadoEstructuras desde el listado.
            final estructura = state.extra;
            if (estructura is! ListadoEstructuras) {
              return const Scaffold(
                body: Center(child: Text('Estructura no encontrada')),
              );
            }
            return InstalarScope(estructura: estructura);
          },
        ),
        GoRoute(
          path: '/listado_estructura',
          builder: (context, state) {
            // Fix: sub_menu_page ya enviaba Obra por extra; la ruta la descartaba
            // y el listado quedaba sin poder cargar remisiones reales de la obra.
            final obra = state.extra;
            if (obra is! Obra) {
              return const Scaffold(
                body: Center(child: Text('Obra no encontrada')),
              );
            }
            return ListadoEstructurasScope(obra: obra);
          },
        ),
        GoRoute(
          path: '/seguimiento',
          // Fix: Scope inyecta SeguimientoController; extra = Obra para listar remisiones del contrato.
          builder: (context, state) {
            final obra = state.extra is Obra ? state.extra as Obra : null;
            return SeguimientoScope(consecutivoObra: obra?.referencia);
          },
        ),
        GoRoute(
          path: '/noconformidades',
          builder: (context, state) {
            // Fix: extra puede ser Obra (submenú) o mapa con obra + codigoRemision (desde Detalles).
            final extra = state.extra;
            Obra? obra;
            String? codigoRemision;
            if (extra is Obra) {
              obra = extra;
            } else if (extra is Map) {
              final rawObra = extra['obra'];
              if (rawObra is Obra) obra = rawObra;
              final rawCodigo = extra['codigoRemision'];
              if (rawCodigo is String) codigoRemision = rawCodigo;
            }
            return NoconformidadesScope(
              obra: obra,
              codigoRemision: codigoRemision,
            );
          },
        ),
        GoRoute(
          path: '/noconformidad_registro',
          builder: (context, state) {
            // Fix: pantalla de registro NC; no usa flujo de remisiones.
            final borrador = state.extra;
            if (borrador is! Noconformidad) {
              return const Scaffold(
                body: Center(child: Text('No conformidad no encontrada')),
              );
            }
            return RegistrarNoconformidadPage(borrador: borrador);
          },
        ),
        GoRoute(
          path: '/tab_list_obras',
          builder: (context, state) {
            final obra = state.extra as Obra;
            return DefaultTabController(
              length: 2,
              child: TabObrasPage(obra: obra),
            );
          },
        ),
        GoRoute(
          path: '/lista_notificaciones',
          builder: (_, _) => const ListaNotificaciones(),
        ),
      ],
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
