import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:phosphor_icons/phosphor_icons.dart';
import 'package:provider/provider.dart';
import 'package:shopping_list_flutter/services/haptic_service.dart';
import 'package:shopping_list_flutter/utils/theme.dart';
import 'package:shopping_list_flutter/widgets/svg_icon.dart';

import '../models/shopping_item.dart';
import '../services/list_service.dart';
import '../utils/date_utils.dart' as date_utils;
import '../widgets/item_tile.dart';
import '../widgets/total_bar.dart';
import 'add_item_screen.dart';

class ListScreen extends StatefulWidget {
  const ListScreen({super.key});

  @override
  State<ListScreen> createState() => _ListScreenState();
}

class _ListScreenState extends State<ListScreen> {
  Future<void> _addItem(BuildContext context) async {
    final result = await Navigator.of(context).push<ShoppingItem>(
      MaterialPageRoute(builder: (context) => const AddItemScreen()),
    );

    if (result != null && context.mounted) {
      context.read<ListService>().addItem(result);
    }
  }

  Future<void> _editItem(BuildContext context, ShoppingItem item) async {
    final result = await Navigator.of(context).push<ShoppingItem>(
      MaterialPageRoute(builder: (context) => AddItemScreen(itemToEdit: item)),
    );

    if (result != null && context.mounted) {
      context.read<ListService>().updateItem(result);
    }
  }

  Future<void> _renameList(BuildContext context, String currentName) async {
    final controller = TextEditingController(text: currentName);

    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        contentPadding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
        title: const Text('Rename List'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'List name',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('SAVE'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && context.mounted) {
      context.read<ListService>().renameCurrentList(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ListService>(
      builder: (context, listService, _) {
        final list = listService.currentList;

        if (list == null) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final items = list.items;
        final hasItems = items.isNotEmpty;

        final ThemeData theme = Theme.of(context);
        final bodyColor = isDark(context)
            ? theme.colorScheme.surfaceContainer
            : theme.colorScheme.surface;

        return Scaffold(
          backgroundColor: bodyColor,
          resizeToAvoidBottomInset: false,
          appBar: AppBar(
            backgroundColor: bodyColor,
            // actions: [SupportButton()],
            // actionsPadding: EdgeInsets.only(right: 16),
            toolbarHeight: kToolbarHeight + 16,
            title: GestureDetector(
              onTap: () => _renameList(context, list.name),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          date_utils.DateUtils.isSameDay(
                                list.createdAt,
                                DateTime.now(),
                              )
                              ? "Today's List"
                              : date_utils.DateUtils.isAfterToday(
                                  list.createdAt,
                                )
                              ? "Future List"
                              : "Past List",
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            // fontWeight: FontWeight.w500,
                            textBaseline: TextBaseline.ideographic,
                            // decoration: TextDecoration.underline,
                            // decorationStyle: TextDecorationStyle.dotted,
                            // decorationThickness: 1.5,
                            // decorationColor: theme.disabledColor,
                            // fontSize: 18,
                          ),
                        ),
                        SizedBox(height: 2),
                        Row(
                          children: [
                            Text(list.name, style: TextStyle(fontSize: 14)),
                            const SizedBox(width: 4),
                            // Icon(
                            //   PhosphorIcons.pencilSimple(
                            //     PhosphorIconsStyle.regular,
                            //   ),
                            //   size: 16,
                            // ),
                            SvgIcon(SvgIcons.edit_outlined, size: 16),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // const SizedBox(width: 12),
                  // Icon(
                  //   PhosphorIcons.textbox(PhosphorIconsStyle.bold),
                  //   size: 24,
                  // ),
                ],
              ),
            ),
            actions: [
              if (kDebugMode)
                IconButton(
                  icon: PhosphorIcon(PhosphorIcons.trash()),
                  onPressed: () {
                    // delete all items
                    final list = context.read<ListService>().currentList;

                    if (list == null) return;

                    for (var item in list.items) {
                      context.read<ListService>().deleteItem(item.id);
                    }
                  },
                ),
            ],
          ),
          body: Column(
            mainAxisSize: MainAxisSize.max,
            children: [
              // if (hasItems)
              TotalBar(
                listTotal: list.totalPrice,
                cartTotal: list.cartTotal,
                itemCount: list.itemCount,
                cartItemCount: list.cartItemCount,
              ),
              Expanded(
                // fit: FlexFit.loose,
                child: hasItems
                    ? Container(
                        decoration: BoxDecoration(),
                        child: ListView.builder(
                          padding: EdgeInsets.only(top: 0),
                          itemCount: items.length,
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return ItemTile(
                              item: item,
                              onToggle: () async {
                                listService.toggleItemInCart(item.id);

                                item.isInCart
                                    ? HapticService.toggleOff()
                                    : HapticService.toggleOn();
                              },
                              onEdit: () => _editItem(context, item),
                              onDelete: () => listService.deleteItem(item.id),
                            );
                          },
                        ),
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Icon(
                            //   Icons.shopping_cart_outlined,
                            //   size: 64,
                            //   color: Theme.of(context).disabledColor,
                            // ),
                            // const SizedBox(height: 16),
                            // Text(
                            //   'No items yet',
                            //   style: Theme.of(context).textTheme.titleMedium
                            //       ?.copyWith(
                            //         color: Theme.of(context).disabledColor,
                            //       ),
                            // ),
                            // const SizedBox(height: 8),
                            // Text(
                            //   'Tap + to add your first item',
                            //   style: Theme.of(context).textTheme.bodyMedium
                            //       ?.copyWith(
                            //         color: Theme.of(context).disabledColor,
                            //       ),
                            // ),
                          ],
                        ),
                      ),
              ),
            ],
          ),
          // floatingActionButtonLocation:
          //     FloatingActionButtonLocation.centerFloat,
          floatingActionButton: FloatingActionButton.extended(
            // heroTag: "list_screen_fab",
            extendedPadding: EdgeInsets.symmetric(
              // vertical: 200,
            ).copyWith(left: 20, right: 24),

            // shape: RoundedRectangleBorder(
            //   borderRadius: BorderRadius.circular(80),
            // ),
            // foregroundColor: theme.colorScheme.primary,
            // backgroundColor: theme.colorScheme.onPrimary,
            // elevation: 1,
            elevation: 0,
            // shape: RoundedSuperellipseBorder(
            //   borderRadius: BorderRadius.circular(80),
            // ),
            icon: Icon(PhosphorIcons.plus(PhosphorIconsStyle.bold), size: 24),
            label: Text('Add New Item'),
            onPressed: () {
              _addItem(context);
            },
          ),
        );
      },
    );
  }
}
