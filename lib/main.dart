import 'package:flutter/material.dart';
import 'package:skala/presentation/page/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MaterialApp(debugShowCheckedModeBanner: false, home: Loginpage()));
}
