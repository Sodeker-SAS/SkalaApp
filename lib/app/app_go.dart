import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/presentation/page/login_page.dart';
import 'package:skala/presentation/page/menu_page.dart';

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
