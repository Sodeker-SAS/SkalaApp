import 'package:flutter/material.dart';
import 'package:skala/core/di/notificaciones_composition.dart';
import 'package:skala/presentation/theme/app_color.dart';

// Fix: solo el ícono + contador de no leídas; el toque lo maneja la píldora
// de ConnectivityStatusOverlay. Se crea al salir de /login, así que recarga
// la bandeja del usuario que acaba de iniciar sesión.
class NotificationBellButton extends StatefulWidget {
  const NotificationBellButton({super.key, this.size = 24});

  final double size;

  @override
  State<NotificationBellButton> createState() => _NotificationBellButtonState();
}

class _NotificationBellButtonState extends State<NotificationBellButton> {
  @override
  void initState() {
    super.initState();
    notificacionesController.load();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: notificacionesController,
      builder: (context, _) {
        final unread = notificacionesController.unreadCount;
        return Badge(
          isLabelVisible: unread > 0,
          backgroundColor: AppColors.danger,
          label: Text(unread > 99 ? '99+' : '$unread'),
          child: Icon(
            Icons.notifications_rounded,
            size: widget.size,
            color: AppColors.primary,
          ),
        );
      },
    );
  }
}
