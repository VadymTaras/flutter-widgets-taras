import 'package:material_ui/material_ui.dart';

import '../models/user.dart';
import '../utils/constants.dart';

/// Профіль користувача. У [isCompact] режимі показує аватар і ім'я в один
/// рядок, у розгорнутому ще роль, email і кнопку редагування. На вузькому
/// екрані (< 360 px) розгорнутий вигляд перебудовується в колонку.
class ProfileWidget extends StatelessWidget {
  final User user;
  final VoidCallback? onEditPressed;
  final bool isCompact;

  const ProfileWidget({
    super.key,
    required this.user,
    this.onEditPressed,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final avatar = CircleAvatar(
      radius: isCompact ? 20 : 36,
      backgroundColor: theme.colorScheme.primaryContainer,
      foregroundColor: theme.colorScheme.onPrimaryContainer,
      child: Text(user.initials, style: TextStyle(fontSize: isCompact ? 16 : 26, fontWeight: FontWeight.w600)),
    );

    if (isCompact) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          avatar,
          const SizedBox(width: 12),
          Flexible(child: Text(user.name, style: theme.textTheme.titleMedium, overflow: TextOverflow.ellipsis)),
        ],
      );
    }

    final info = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(user.name, style: theme.textTheme.titleLarge),
        const SizedBox(height: 2),
        Text(user.role, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
        const SizedBox(height: 6),
        Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.mail_outline, size: 16, color: theme.colorScheme.primary),
          const SizedBox(width: 6),
          Flexible(child: Text(user.email, overflow: TextOverflow.ellipsis)),
        ]),
      ],
    );

    return Container(
      padding: const EdgeInsets.all(kPadding),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(kRadius),
      ),
      child: LayoutBuilder(builder: (context, c) {
        final narrow = c.maxWidth < 360;
        final edit = onEditPressed == null
            ? null
            : IconButton(
                tooltip: 'Редагувати',
                onPressed: onEditPressed,
                icon: const Icon(Icons.edit_outlined),
              );
        if (narrow) {
          return Column(children: [avatar, const SizedBox(height: 12), info, ?edit]);
        }
        return Row(children: [
          avatar,
          const SizedBox(width: kPadding),
          Expanded(child: info),
          ?edit,
        ]);
      }),
    );
  }
}
