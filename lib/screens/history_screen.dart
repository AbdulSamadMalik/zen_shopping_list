import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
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

    final theme = Theme.of(context);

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
                        style: theme.textTheme.headlineSmall,
                      ),
                    ),
                    if (isCurrentList)
                      Chip(
                        shape: StadiumBorder(),
                        side: BorderSide.none,
                        label: const Text(
                          'Selected',
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        backgroundColor: theme.colorScheme.primaryContainer,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  _formatDate(list.createdAt),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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
                    height: 48,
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
    final theme = Theme.of(context);
    final bodyColor = theme.colorScheme.surfaceContainer;

    bool isDark() => theme.colorScheme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: bodyColor,
      appBar: AppBar(title: const Text('History'), backgroundColor: bodyColor),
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
                  Icon(Icons.history, size: 64, color: theme.disabledColor),
                  const SizedBox(height: 16),
                  Text(
                    'No history yet',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: theme.disabledColor,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Your past lists will appear here',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.disabledColor,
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
                color: (isDark()
                    ? theme.colorScheme.surfaceContainerHighest.withValues(
                        alpha: 0.6,
                      )
                    : Colors.white.withValues(alpha: 0.8)),
                clipBehavior: Clip.antiAlias,
                elevation: 0,
                margin: const EdgeInsets.symmetric(
                  horizontal: 12,
                ).copyWith(bottom: 2),
                shape: RoundedRectangleBorder(
                  // borderRadius: BorderRadius.circular(24),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(index == 0 ? 20 : 8),
                    topRight: Radius.circular(index == 0 ? 20 : 8),
                    bottomLeft: Radius.circular(
                      index == sortedLists.length - 1 ? 20 : 8,
                    ),
                    bottomRight: Radius.circular(
                      index == sortedLists.length - 1 ? 20 : 8,
                    ),
                  ),
                  // side: BorderSide(
                  //   width: 1,
                  //   // color: theme.colorScheme.onSurface.withValues(alpha: 0.08),
                  //   color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  // ),
                ),
                child: ListTile(
                  splashColor: Colors.transparent,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  leading: CircleAvatar(
                    radius: 26,
                    backgroundColor: isCurrentList
                        ? theme.colorScheme.primary
                        : (isDark()
                              ? Colors.white.withValues(alpha: 0.1)
                              : theme.colorScheme.surfaceContainerHigh
                                    .withValues(alpha: 0.8)),
                    child: Icon(
                      size: 26,
                      color: isCurrentList
                          ? theme.colorScheme.onPrimary
                          : theme.colorScheme.onSurfaceVariant,
                      isCurrentList
                          ? PhosphorIcons.shoppingBag()
                          : PhosphorIcons.clockCounterClockwise(),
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
                  trailing: Icon(
                    PhosphorIcons.caretRight(PhosphorIconsStyle.regular),
                  ),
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
    final textStyle = Theme.of(
      context,
    ).textTheme.bodyLarge?.copyWith(letterSpacing: -0.2);

    return Row(
      children: [
        // Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        // const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: textStyle?.copyWith(fontWeight: FontWeight.w500),
          ),
        ),
        Text(value, style: textStyle?.copyWith(fontWeight: FontWeight.bold)),
      ],
    );
  }
}
