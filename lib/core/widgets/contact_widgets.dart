import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../app/theme/app_spacing.dart';
import '../extensions/context_extensions.dart';
import 'app_card.dart';

/// List row for people and companies (customers, suppliers).
class ContactCard extends StatelessWidget {
  const ContactCard({
    required this.name,
    super.key,
    this.subtitle,
    this.onTap,
    this.color = AppColors.navy,
  });

  final String name;
  final String? subtitle;
  final VoidCallback? onTap;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: [
          ContactAvatar(name: name, color: color),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted),
        ],
      ),
    );
  }
}

class ContactAvatar extends StatelessWidget {
  const ContactAvatar({
    required this.name,
    super.key,
    this.color = AppColors.navy,
    this.radius = 22,
  });

  final String name;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: color.withValues(alpha: 0.1),
      child: Text(
        name.initials,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.w700,
          fontSize: radius * 0.7,
        ),
      ),
    );
  }
}

class ContactDetailsCard extends StatelessWidget {
  const ContactDetailsCard({required this.rows, super.key});

  /// Pairs of icon and value; rows with null values are skipped.
  final List<(IconData, String?)> rows;

  @override
  Widget build(BuildContext context) {
    final visible = rows
        .where((row) => row.$2 != null && row.$2!.isNotEmpty)
        .toList();
    if (visible.isEmpty) {
      return const AppCard(child: Text('No contact information yet.'));
    }
    return AppCard(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Column(
        children: [
          for (final (icon, value) in visible)
            ListTile(
              dense: true,
              leading: Icon(icon, size: 20),
              title: SelectableText(
                value!,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
        ],
      ),
    );
  }
}
