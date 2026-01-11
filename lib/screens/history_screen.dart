import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/shopping_list.dart';
import '../services/list_service.dart';
import '../utils/date_utils.dart' as date_utils;

class HistoryScreen extends StatelessWidget {
  final VoidCallback onSwitchToCurrentList;

  const HistoryScreen({super.key, required this.onSwitchToCurrentList});

  String _formatDate(DateTime date) {
    return date_utils.DateUtils.formatListDate(date);
  }

  String _getRelativeDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final listDate = DateTime(date.year, date.month, date.day);

    final difference = today.difference(listDate).inDays;

    if (difference == 0) return 'Today';
    if (difference == 1) return 'Yesterday';
    if (difference < 7) return '$difference days ago';
    if (difference < 30) {
      final weeks = (difference / 7).floor();
      return weeks == 1 ? '1 week ago' : '$weeks weeks ago';
    }
    if (difference < 365) {
      final months = (difference / 30).floor();
      return months == 1 ? '1 month ago' : '$months months ago';
    }
    final years = (difference / 365).floor();
    return years == 1 ? '1 year ago' : '$years years ago';
  }

  Future<void> _showListDetails(BuildContext context, ShoppingList list) async {
    final listService = context.read<ListService>();
    final isCurrentList = listService.currentList?.id == list.id;

    await showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    list.name,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                if (isCurrentList)
                  Chip(
                    label: const Text('Current'),
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.primaryContainer,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              _formatDate(list.createdAt),
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 24),
            _InfoRow(
              icon: Icons.shopping_cart,
              label: 'Items',
              value: '${list.cartItemCount}/${list.itemCount}',
            ),
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.attach_money,
              label: 'Total',
              value: '\$${list.totalPrice.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 12),
            _InfoRow(
              icon: Icons.check_circle,
              label: 'Cart Total',
              value: '\$${list.cartTotal.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 24),
            if (!isCurrentList)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () async {
                    await listService.switchToList(list.id);
                    if (context.mounted) {
                      Navigator.of(context).pop();
                      onSwitchToCurrentList();

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Switched to "${list.name}"'),
                          behavior: SnackBarBehavior.floating,
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.open_in_new),
                  label: const Text('Open This List'),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('History')),
      body: Consumer<ListService>(
        builder: (context, listService, _) {
          final allLists = listService.allLists;
          final sortedLists = List<ShoppingList>.from(allLists)
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          if (sortedLists.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: Theme.of(context).disabledColor,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No history yet',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: Theme.of(context).disabledColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your past lists will appear here',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).disabledColor,
                    ),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8),
            itemCount: sortedLists.length,
            itemBuilder: (context, index) {
              final list = sortedLists[index];
              final isCurrentList = listService.currentList?.id == list.id;

              return Card(
                clipBehavior: Clip.antiAlias,
                elevation: 0,
                margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    backgroundColor: isCurrentList
                        ? Theme.of(context).colorScheme.primaryContainer
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Icon(
                      isCurrentList ? Icons.shopping_bag : Icons.history,
                      color: isCurrentList
                          ? Theme.of(context).colorScheme.onPrimaryContainer
                          : Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                  ),
                  title: Text(
                    list.name,
                    style: TextStyle(
                      fontWeight: isCurrentList
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text(_getRelativeDate(list.createdAt)),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.shopping_cart,
                            size: 14,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text('${list.cartItemCount}/${list.itemCount} items'),
                          const SizedBox(width: 16),
                          Icon(
                            Icons.attach_money,
                            size: 14,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                          ),
                          const SizedBox(width: 4),
                          Text('\$${list.cartTotal.toStringAsFixed(2)}'),
                        ],
                      ),
                    ],
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _showListDetails(context, list),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Text(label, style: Theme.of(context).textTheme.bodyLarge),
        ),
        Text(
          value,
          style: Theme.of(
            context,
          ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
