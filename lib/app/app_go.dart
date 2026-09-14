import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/presentation/page/widget/detalles_remision/detalles_remision_page.dart';
import 'package:skala/presentation/page/firma_page.dart';
import 'package:skala/domian/entities/listado_estructuras.dart';
import 'package:skala/presentation/page/widget/instalar/instalar_page.dart';
import 'package:skala/presentation/page/widget/lista_obras/lista_obras_page.dart';
import 'package:skala/presentation/page/widget/lista_remision/lista_remision_page.dart';
import 'package:skala/presentation/page/widget/listado_estructura/listado_estructuras.dart'
    hide ListadoEstructuras;
import 'package:skala/presentation/page/widget/login/login_page.dart';
import 'package:skala/presentation/page/menu_scope.dart';
import 'package:skala/domian/entities/noconformidad/noconformidad.dart';
import 'package:skala/presentation/page/widget/no_conformidades/noconformidades_page.dart';
import 'package:skala/presentation/page/widget/registrar_no_conformidades/registrar_noconformidad_page.dart';
import 'package:skala/presentation/page/scaner_page.dart';
import 'package:skala/presentation/page/widget/seguimiento/seguimiento_page.dart';
import 'package:skala/presentation/page/widget/sub_menu/sub_menu_page.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/fecha_qx_date_picker_theme.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  GoRouter? _router;

  @override
  void initState() {
    super.initState();
    // Fix: restaurar sesión al arrancar; menú si token vigente o renovado.
    _bootstrapSesion();
  }

  Future<void> _bootstrapSesion() async {
    // Fix: monitor de red + flush de cola local al recuperar internet.
    await startAppConnectivity();
    final sesion = await createRestaurarSesionUseCase()();
    if (!mounted) return;
    setState(() {
      _router = _createRouter(
        initialLocation: sesion != null ? '/menu' : '/login',
      );
    });
  }

  GoRouter _createRouter({required String initialLocation}) {
    return GoRouter(
      initialLocation: initialLocation,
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
          path: '/scaner',
          builder: (context, state) {
            // Fix: ?modo=codigo → devolver String al caller (lista NC).
            final soloCodigo = state.uri.queryParameters['modo'] == 'codigo';
            return ScanerScope(soloDevolverCodigo: soloCodigo);
          },
        ),
        GoRoute(
          path: '/info_estructura',
          builder: (context, state) {
            final extra = state.extra;
            if (extra is DetalleRemisionRouteArgs) {
              return InfoEstructuraScope(
                remision: extra.remision,
                obra: extra.obra,
              );
            }
            // Fix: el escáner aún envía solo Remision; Obra placeholder hasta enlazar contexto.
            final remision = extra as Remision;
            return InfoEstructuraScope(
              remision: remision,
              obra: Obra(
                nombreobra: '',
                fechaCreacion: DateTime.fromMillisecondsSinceEpoch(0),
                direccion: '',
                referencia: '',
                estado: '',
              ),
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
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final router = _router;
    // Fix: splash mientras se restaura/renueva la sesión guardada.
    if (router == null) {
      return const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: Scaffold(body: Center(child: CircularProgressIndicator())),
      );
    }

    return MaterialApp.router(
      routerConfig: router,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ),
        // Refactor: estilos globales del CalendarDatePicker usados por FechaQxPicker.
        datePickerTheme: buildFechaQxDatePickerTheme(),
      ),
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('es', '')],
    );
  }
}
