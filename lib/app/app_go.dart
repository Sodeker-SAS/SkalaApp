import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/controller/lista_obras_controller.dart';
import 'package:skala/presentation/page/lista_obras_page.dart';
import 'package:skala/presentation/page/login_page.dart';
import 'package:skala/presentation/page/menu_page.dart';
import 'package:skala/presentation/page/sub_menu_page.dart';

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
        builder: (_, _) => ListaObrasPage(controller: ListaObrasController()),
      ),
      GoRoute(path: '/submennu_obra', builder: (_, _) => SubMenuPage()),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
    );
  }
}
