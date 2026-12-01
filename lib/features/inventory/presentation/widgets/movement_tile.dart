import 'package:material_ui/material_ui.dart';

import '../../../../app/theme/app_colors.dart';
import '../../../../core/utils/date_formatter.dart';
import '../../../../core/widgets/common_widgets.dart';
import '../../domain/entities/inventory_movement.dart';

class MovementTile extends StatelessWidget {
  const MovementTile({
    required this.movement,
    super.key,
    this.showProduct = true,
    this.onTap,
  });

  final InventoryMovement movement;
  final bool showProduct;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final positive = movement.quantityChange > 0;
    final color = positive ? AppColors.emeraldDark : AppColors.danger;
    final icon = switch (movement.movementType) {
      MovementType.stockIn => Icons.south_west_rounded,
      MovementType.stockOut => Icons.north_east_rounded,
      MovementType.adjustment => Icons.tune_rounded,
      MovementType.sale => Icons.shopping_bag_outlined,
    };
    final title = showProduct
        ? movement.productName ?? 'Product'
        : movement.movementType.label;
    final subtitle = [
      if (showProduct) movement.movementType.label,
      movement.reason,
      DateFormatter.relative(movement.createdAt),
    ].join(' · ');

    return ListTile(
      onTap: onTap,
      leading: IconBadge(
        icon: icon,
        size: 40,
        background: positive ? AppColors.emeraldSoft : AppColors.dangerSoft,
        foreground: color,
      ),
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle, maxLines: 2, overflow: TextOverflow.ellipsis),
      trailing: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(
            '${positive ? '+' : ''}${movement.quantityChange}',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 16,
            ),
          ),
          Text(
            '${movement.quantityBefore} → ${movement.quantityAfter}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
