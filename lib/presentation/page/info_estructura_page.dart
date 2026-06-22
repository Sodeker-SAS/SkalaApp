import 'package:flutter/material.dart';
import 'package:skala/domian/entities/remision.dart';

class InfoEstructuraPage extends StatefulWidget {
  const InfoEstructuraPage({super.key, required this.remision});

  final Remision remision;

  @override
  State<InfoEstructuraPage> createState() => _InfoEstructuraPageState();
}

class _InfoEstructuraPageState extends State<InfoEstructuraPage> {
  @override
  Widget build(BuildContext context) {
    // Fix: la pantalla no recibía datos al navegar desde el listado o el escáner.
    return Scaffold(
      appBar: AppBar(title: const Text('Info estructura')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(
          'Remisión: ${widget.remision.codigoRemision}',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
