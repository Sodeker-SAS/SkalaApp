import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/notificaciones_composition.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/presentation/controller/notificaciones_controller.dart';
import 'package:skala/presentation/page/widget/lista_notificaciones/notificacion_card.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/remision_from_push_data.dart';

// Fix: bandeja de notificaciones del usuario con sesión; recarga al abrir
// (y purga las leídas de más de 7 días vía ListNotificationsUseCase).
class ListaNotificaciones extends StatefulWidget {
  const ListaNotificaciones({super.key});

  @override
  State<ListaNotificaciones> createState() => _ListaNotificacionesState();
}

class _ListaNotificacionesState extends State<ListaNotificaciones> {
  NotificacionesController get _controller => notificacionesController;

  @override
  void initState() {
    super.initState();
    _controller.load();
  }

  Future<void> _open(AppNotificaciones notification) async {
    await _controller.markRead(notification);
    final remision = remisionFromPushData(notification.data);
    if (remision == null || !mounted) return;
    context.push('/info_estructura', extra: remision);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.remisionBodyBackground,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textWhite,
        centerTitle: true,
        title: const Text('Notificaciones'),
      ),
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) {
          final items = _controller.items;
          if (_controller.isLoading && items.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return RefreshIndicator(
            onRefresh: _controller.load,
            child: items.isEmpty
                ? _EmptyState(message: _controller.errorMessage)
                : ListView.builder(
                    padding: const EdgeInsets.only(top: 10, bottom: 24),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final notification = items[index];
                      return NotificacionCard(
                        notification: notification,
                        onTap: () => _open(notification),
                      );
                    },
                  ),
          );
        },
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    // Fix: ListView para que el pull-to-refresh funcione también vacío.
    return ListView(
      children: [
        const SizedBox(height: 120),
        Icon(
          Icons.notifications_none_rounded,
          size: 64,
          color: AppColors.textGrey,
        ),
        const SizedBox(height: 12),
        Text(
          message ?? 'No tienes notificaciones',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textGrey),
        ),
      ],
    );
  }
}
