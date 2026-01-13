import 'package:flutter/material.dart';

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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
      decoration: BoxDecoration(
        // color: theme.colorScheme.surfaceContainerHighest,
        color: theme.colorScheme.primaryContainer,
        // border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                hasNoItems
                    ? "Cart Empty"
                    : 'Cart: $cartItemCount/$itemCount items',
                style: theme.textTheme.bodySmall,
              ),
              SizedBox(height: 2),
              Text(
                hasNoItems
                    ? "No Items"
                    : '\$${cartTotal.toStringAsFixed(2)} / \$${listTotal.toStringAsFixed(2)}',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
