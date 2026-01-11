import 'package:flutter/material.dart';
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
        color: Colors.red,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => onDelete(),
      child: ListTile(
        leading: Checkbox(value: isInCart, onChanged: (_) => onToggle()),
        title: Text(
          item.name,
          style: TextStyle(
            decoration: isInCart ? TextDecoration.lineThrough : null,
            color: isInCart ? theme.disabledColor : null,
          ),
        ),
        subtitle: Text(
          '${item.quantity} ${item.unit}${item.price != null ? ' • \$${(item.price! * item.quantity).toStringAsFixed(2)}' : ''}',
          style: TextStyle(
            color: isInCart
                ? theme.disabledColor
                : theme.textTheme.bodySmall?.color,
          ),
        ),
        trailing: IconButton(
          icon: const Icon(Icons.edit, size: 20),
          onPressed: onEdit,
        ),
        onTap: onToggle,
      ),
    );
  }
}
