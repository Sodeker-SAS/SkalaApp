import 'package:flutter/material.dart';
import 'package:skala/presentation/theme/app_color.dart';

class SubMenuPage extends StatefulWidget {
  const SubMenuPage({super.key});
  @override
  State<SubMenuPage> createState() => _SubMenuPageState();
}

class _SubMenuPageState extends State<SubMenuPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        foregroundColor: AppColors.text3,
        backgroundColor: AppColors.primary,
        title: Text(''),
      ),
    );
  }
}
