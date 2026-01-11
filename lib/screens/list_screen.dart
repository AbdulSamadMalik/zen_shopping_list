import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/shopping_item.dart';
import '../services/list_service.dart';
import '../widgets/item_tile.dart';
import '../widgets/total_bar.dart';
import 'add_item_screen.dart';

class ListScreen extends StatelessWidget {
  const ListScreen({super.key});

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

        return Scaffold(
          appBar: AppBar(
            title: GestureDetector(
              onTap: () => _renameList(context, list.name),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(list.name),
                  const SizedBox(width: 4),
                  const Icon(Icons.edit, size: 18),
                ],
              ),
            ),
          ),
          body: Column(
            children: [
              Expanded(
                child: hasItems
                    ? ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          final item = items[index];
                          return ItemTile(
                            item: item,
                            onToggle: () =>
                                listService.toggleItemInCart(item.id),
                            onEdit: () => _editItem(context, item),
                            onDelete: () => listService.deleteItem(item.id),
                          );
                        },
                      )
                    : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.shopping_cart_outlined,
                              size: 64,
                              color: Theme.of(context).disabledColor,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No items yet',
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    color: Theme.of(context).disabledColor,
                                  ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap + to add your first item',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(context).disabledColor,
                                  ),
                            ),
                          ],
                        ),
                      ),
              ),
              if (hasItems)
                TotalBar(
                  listTotal: list.totalPrice,
                  cartTotal: list.cartTotal,
                  itemCount: list.itemCount,
                  cartItemCount: list.cartItemCount,
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _addItem(context),
            child: const Icon(Icons.add),
          ),
        );
      },
    );
  }
}
