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

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Cart: $cartItemCount/$itemCount items',
                style: theme.textTheme.bodySmall,
              ),
              Text(
                '\$${cartTotal.toStringAsFixed(2)} / \$${listTotal.toStringAsFixed(2)}',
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
