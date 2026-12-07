import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:skala/core/di/app_composition.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/presentation/controller/notificaciones_controller.dart';
import 'package:skala/presentation/page/widget/lista_notificaciones/notificacion_card.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/open_remision_from_notification.dart';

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
    // Fix: load() notifica de inmediato; esperar al primer frame evita
    // "setState() or markNeedsBuild() called during build" (controller global).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _controller.load();
    });
  }

  Future<void> _open(AppNotificaciones notification) async {
    await _controller.markRead(notification);
    if (!mounted) return;
    // Fix: buscar la remisión completa antes de abrir (obra, dirección, fecha).
    await openRemisionFromNotification(
      router: GoRouter.of(context),
      data: notification.data,
      loadingContext: context,
    );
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
