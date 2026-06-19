import 'package:flutter/material.dart';
import 'package:skala/app/app_go.dart';
import 'package:skala/core/logging/app_logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  registerAppLogger(createAppLogger());
  runApp(MainApp());
}
