import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:provider/provider.dart';
import 'package:shopping_list_flutter/services/currency_service.dart';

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
    return date_utils.DateUtils.formatRelativeDate(date);
  }

  Future<void> _showListDetails(BuildContext context, ShoppingList list) async {
    final listService = context.read<ListService>();
    final isCurrentList = listService.currentList?.id == list.id;

    await showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: StreamBuilder(
          stream: currencyService.currencyStream,
          builder: (context, asyncSnapshot) {
            final cUI = getCurrencyUIData(asyncSnapshot);

            return Column(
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
                        side: BorderSide.none,
                        label: const Text(
                          'Selected',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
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
                  value:
                      '${cUI.currencySymbol}${cUI.currencySpace}${list.totalPrice.toStringAsFixed(2)}',
                ),
                const SizedBox(height: 12),
                _InfoRow(
                  icon: Icons.check_circle,
                  label: 'Cart Total',
                  value:
                      '${cUI.currencySymbol}${cUI.currencySpace}${list.cartTotal.toStringAsFixed(2)}',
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

                          // ScaffoldMessenger.of(context).showSnackBar(
                          //   SnackBar(
                          //     content: Text('Switched to "${list.name}"'),
                          //     behavior: SnackBarBehavior.fixed,
                          //   ),
                          // );
                        }
                      },
                      icon: const Icon(Icons.open_in_new),
                      label: const Text('Open This List'),
                    ),
                  ),
              ],
            );
          },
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
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: Icon(
                      isCurrentList
                          ? PhosphorIcons.shoppingBag()
                          : PhosphorIcons.clockCounterClockwise(),
                      color: isCurrentList
                          ? Theme.of(context).colorScheme.onPrimary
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
                      Row(
                        children: [
                          Text('${list.cartItemCount}/${list.itemCount} items'),
                          const SizedBox(width: 12),
                          StreamBuilder(
                            stream: currencyService.currencyStream,
                            builder: (context, asyncSnapshot) {
                              final cUI = getCurrencyUIData(asyncSnapshot);
                              return Text(
                                '${cUI.currencySymbol}${cUI.currencySpace}${list.cartTotal.toStringAsFixed(2)}',
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(_getRelativeDate(list.createdAt)),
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
        // Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        // const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w400),
          ),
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
