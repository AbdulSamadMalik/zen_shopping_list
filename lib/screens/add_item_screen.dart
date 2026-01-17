import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

import '../models/shopping_item.dart';
import '../utils/constants.dart';
import '../utils/date_utils.dart' as date_utils;

class AddItemScreen extends StatefulWidget {
  final ShoppingItem? itemToEdit;

  const AddItemScreen({super.key, this.itemToEdit});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  late final TextEditingController _nameController;
  late final TextEditingController _quantityController;
  late final TextEditingController _priceController;
  late String _selectedUnit;

  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final item = widget.itemToEdit;
    _nameController = TextEditingController(text: item?.name ?? '');
    _quantityController = TextEditingController(
      text: item?.quantity.toInt().toString() ?? '1',
    );
    _priceController = TextEditingController(
      text: item?.price?.toString() ?? '',
    );
    _selectedUnit = item?.unit ?? 'pcs';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final item = ShoppingItem(
      id: widget.itemToEdit?.id ?? date_utils.DateUtils.generateListId(),
      name: _nameController.text.trim(),
      quantity: double.tryParse(_quantityController.text) ?? 1.0,
      unit: _selectedUnit,
      price: double.tryParse(_priceController.text),
      isInCart: widget.itemToEdit?.isInCart ?? false,
    );

    Navigator.of(context).pop(item);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.itemToEdit != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Item' : 'Add Item'),
        // actions: [TextButton(onPressed: _submit, child: const Text('SAVE'))],
      ),
      floatingActionButton: FloatingActionButton.extended(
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
        icon: Icon(
          isEditing
              ? PhosphorIcons.floppyDisk(PhosphorIconsStyle.bold)
              : PhosphorIcons.check(PhosphorIconsStyle.bold),
          size: isEditing ? 22 : 24,
        ),
        // icon: Icon(PhosphorIcons.keyReturn(PhosphorIconsStyle.bold), size: 24),
        label: Text(isEditing ? 'Save Changes' : 'Add New Item'),
        onPressed: _submit,
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Item name *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter an item name';
                }
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedUnit,
                    decoration: const InputDecoration(
                      labelText: 'Unit',
                      border: OutlineInputBorder(),
                    ),
                    items: AppConstants.defaultUnits.map((unit) {
                      return DropdownMenuItem(value: unit, child: Text(unit));
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedUnit = value);
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _priceController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Price (per unit)',
                border: OutlineInputBorder(),
                prefixText: '\$ ',
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
              ],
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
    );
  }
}
