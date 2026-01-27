import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shopping_list_flutter/services/currency_service.dart';

class TotalBar extends StatelessWidget {
  final double listTotal;
  final double cartTotal;
  final int itemCount;
  final int cartItemCount;

  const TotalBar({
    super.key,
    required this.listTotal,
    required this.cartTotal,
    required this.itemCount,
    required this.cartItemCount,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasNoItems = itemCount == 0 && cartItemCount == 0;

    final textColor = theme.colorScheme.onPrimaryContainer;

    return StreamBuilder(
      stream: currencyService.currencyStream,
      builder: (context, asyncSnapshot) {
        final cUI = getCurrencyUIData(asyncSnapshot);

        return Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 12,
          ).copyWith(right: 28),
          decoration: BoxDecoration(
            // color: theme.colorScheme.surfaceContainerHighest,
            color: theme.colorScheme.primaryContainer,
            // border: Border.symmetric(
            //   horizontal: BorderSide(color: theme.dividerColor),
            // ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Icon(
                PhosphorIcons.shoppingCart(PhosphorIconsStyle.regular),
                color: textColor,
              ),
              Spacer(),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    hasNoItems
                        ? "Cart Empty"
                        : 'Cart: $cartItemCount/$itemCount items',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: textColor.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    hasNoItems
                        ? "No Items"
                        : '${cUI.currencySymbol}${cUI.currencySpace}${cartTotal.toStringAsFixed(2)} / ${cUI.currencySymbol}${cUI.currencySpace}${listTotal.toStringAsFixed(2)}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                  ),
                ],
              ),

              // SizedBox(width: 20),
            ],
          ),
        );
      },
    );
  }
}
