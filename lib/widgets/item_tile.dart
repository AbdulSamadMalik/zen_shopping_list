import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:shopping_list_flutter/services/currency_service.dart';
import 'package:shopping_list_flutter/utils/theme.dart';
import 'package:shopping_list_flutter/widgets/svg_icon.dart';

import '../models/shopping_item.dart';

class ItemTile extends StatelessWidget {
  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isInCart = item.isInCart;

    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: isDark(context) ? Colors.red.shade900 : Colors.red.shade100,
        child: Icon(
          PhosphorIcons.trash(),
          color: isDark(context) ? Colors.white : Colors.black,
        ),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        // dense: true,
        // visualDensity: VisualDensity.compact,
        contentPadding: EdgeInsets.symmetric(horizontal: 16),
        minTileHeight: 66, // default is 72,
        // contentPadding: .zero,
        leading: AnimatedOpacity(
          opacity: isInCart ? 0.3 : 1,
          duration: Duration(milliseconds: 200),
          child: Transform.scale(
            scale: 1.1,
            child: Checkbox(
              // splashRadius: 48,
              // materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              // materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              value: isInCart,
              onChanged: (_) => onToggle(),
              side: BorderSide(
                color: theme.colorScheme.onSurfaceVariant.withValues(
                  alpha: 0.8,
                ),
                width: 1.5,
              ),
              shape: RoundedSuperellipseBorder(
                // borderRadius: BorderRadius.circular(7),
                borderRadius: BorderRadius.circular(4),
              ),
              // shape: CircleBorder(eccentricity: ),
            ),
          ),
        ),
        title: Text(
          item.name,
          style: TextStyle(
            // decoration: isInCart ? TextDecoration.lineThrough : null,
            // decorationStyle: TextDecorationStyle.wavy,
            // decorationStyle: TextDecorationStyle.solid,
            // // decorationThickness: 5,
            // decorationThickness: 1.5,
            // decorationColor: theme.colorScheme.onSurfaceVariant.withValues(
            //   alpha: 0.7,
            // ),
            // decorationColor: _isDark()
            //     ? primaryColor[700]?.withValues(alpha: 0.6)
            //     : primaryColor[300]?.withValues(alpha: 0.6),
            color: isInCart ? theme.disabledColor : null,
            fontWeight: FontWeight.bold,
            fontSize: 15.3,
          ),
        ),
        subtitle: StreamBuilder(
          stream: currencyService.currencyStream,
          builder: (context, asyncSnapshot) {
            final cUI = getCurrencyUIData(asyncSnapshot);

            return Text(
              '${item.quantity.toInt()} ${item.unit}${item.price != null ? ' = ${cUI.currencySymbol}${cUI.currencySpace}${(item.price! * item.quantity).toStringAsFixed(2)}' : ''}',
              style: TextStyle(
                // fontWeight: FontWeight.w600,
                color: isInCart
                    ? theme.disabledColor
                    : theme.textTheme.bodySmall?.color,
                fontSize: 14.8,

                // decoration: isInCart ? TextDecoration.lineThrough : null,
                // decorationThickness: 1,
                // decorationColor: theme.colorScheme.onSurfaceVariant.withValues(
                //   alpha: 0.8,
                // ),
              ),
            );
          },
        ),
        trailing: IconButton(
          tooltip: 'Edit Item',
          // icon: const Icon(Icons.edit, size: 20),
          // icon: Icon(
          //   // PhosphorIcons.pencilSimple(PhosphorIconsStyle.regular),
          //   // PhosphorIcons.caretDoubleRight(PhosphorIconsStyle.bold),
          //   PhosphorIcons.pencilSimple(PhosphorIconsStyle.light),
          //   size: 24,
          //   color: theme.colorScheme.onSurfaceVariant.withValues(
          //     alpha: item.isInCart ? 0.5 : 0.8,
          //   ),
          // ),
          icon: SvgIcon(
            SvgIcons.edit_outlined,
            color: theme.colorScheme.onSurfaceVariant.withValues(
              alpha: item.isInCart ? 0.5 : 0.8,
            ),
          ),
          onPressed: onEdit,
        ),
        onTap: onToggle,
      ),
    );
  }
}
