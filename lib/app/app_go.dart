import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domian/entities/obra.dart';
import 'package:skala/domian/entities/remision.dart';
import 'package:skala/presentation/page/info_estructura_page.dart';
import 'package:skala/presentation/page/lista_obras_page.dart';
import 'package:skala/presentation/page/lista_remision_page.dart';
import 'package:skala/presentation/page/login_page.dart';
import 'package:skala/presentation/page/menu_page.dart';
import 'package:skala/presentation/page/scaner_page.dart';
import 'package:skala/presentation/page/sub_menu_page.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/theme/fecha_qx_date_picker_theme.dart';

class MainApp extends StatefulWidget {
  const MainApp({super.key});

  @override
  State<MainApp> createState() => _MainAppState();
}

class _MainAppState extends State<MainApp> {
  late final GoRouter _router = GoRouter(
    initialLocation: '/login',
    routes: [
      GoRoute(path: '/login', builder: (_, _) => Loginpage()),
      GoRoute(path: '/menu', builder: (_, _) => MenuPage()),
      GoRoute(
        path: '/listado_obras',
        builder: (_, _) => const ListaObrasScope(),
      ),

      GoRoute(
        path: '/submennu_obra',
        builder: (context, state) {
          final obra = state.extra as Obra;
          return SubMenuPage(obra: obra);
        },
      ),
      GoRoute(
        path: '/listado_remision',
        builder: (_, _) => const ListadoRemisionScope(),
      ),
      GoRoute(
        path: '/scaner',
        builder: (_, _) => ScanerPage(
          obtenerRemisionPorCodigo: createObtenerRemisionPorCodigoUseCase(),
        ),
      ),
      GoRoute(
        path: '/info_estructura',
        builder: (context, state) {
          final remision = state.extra as Remision;
          return InfoEstructuraPage(remision: remision);
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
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
