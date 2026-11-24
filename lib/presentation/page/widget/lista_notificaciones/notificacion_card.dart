import 'package:material_ui/material_ui.dart';
import 'package:skala/domain/entities/app_notificaciones.dart';
import 'package:skala/presentation/theme/app_color.dart';
import 'package:skala/presentation/utils/notification_date_format.dart';

// Fix: tarjeta de la bandeja — borde izquierdo, punto rojo y chip "Nueva"
// solo en no leídas.
class NotificacionCard extends StatelessWidget {
  const NotificacionCard({
    super.key,
    required this.notification,
    required this.onTap,
  });

  final AppNotificaciones notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(
                color: isUnread ? AppColors.primary : Colors.grey.shade300,
                width: 4,
              ),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(12, 14, 8, 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Avatar(showDot: isUnread),
              const SizedBox(width: 12),
              Expanded(child: _Content(notification: notification)),
              if (isUnread) const _NewChip(),
              Icon(Icons.chevron_right, color: AppColors.textGrey),
            ],
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.showDot});

  final bool showDot;

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: AppColors.primary,
          child: Icon(Icons.notifications, color: AppColors.textWhite),
        ),
        if (showDot)
          Positioned(
            right: 0,
            top: 0,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: AppColors.danger,
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.textWhite, width: 1.5),
              ),
            ),
          ),
      ],
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.notification});

  final AppNotificaciones notification;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          notification.title,
          style: theme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          notification.body,
          style: theme.bodyMedium?.copyWith(color: AppColors.textGrey),
        ),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.fechaQxTodayBackground,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.schedule, size: 16, color: AppColors.primary),
              const SizedBox(width: 6),
              Text(
                formatNotificationDate(notification.receivedAt),
                style: theme.labelMedium?.copyWith(color: AppColors.primary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NewChip extends StatelessWidget {
  const _NewChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(left: 8),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        'Nueva',
        style: TextStyle(
          color: AppColors.textWhite,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
