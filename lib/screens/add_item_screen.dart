import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';
import 'package:shopping_list_flutter/services/currency_service.dart';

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
      text: item?.quantity.toInt().toString() ?? '',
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
    final mq = MediaQuery.of(context);
    final hPadding = (mq.size.width * 0.07).round().toDouble();
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: AppBar(
        centerTitle: false,
        title: Text(isEditing ? 'Edit Item' : 'Add New Item'),
        // actions: [TextButton(onPressed: _submit, child: const Text('SAVE'))],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: hPadding,
            vertical: hPadding / 1.8,
          ),
          children: [
            TextFormField(
              autovalidateMode: AutovalidateMode.onUserInteraction,
              controller: _nameController,
              autofocus: true,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Item name *',
                border: OutlineInputBorder(),
                floatingLabelBehavior: FloatingLabelBehavior.always,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Please enter an item name';
                } else if (value.trim().isEmpty) {
                  return 'Please enter a valid name';
                }
                return null;
              },
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      border: OutlineInputBorder(),
                      hintText: '1',
                      hintStyle: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.5,
                        ),
                      ),
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d*')),
                    ],
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  flex: 3,
                  child: ExcludeFocus(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        return DropdownMenuFormField<String>(
                          width: constraints.maxWidth,
                          // initialValue: _selectedUnit,
                          // decoration: const InputDecoration(
                          //   labelText: 'Unit',
                          //   border: OutlineInputBorder(),
                          // ),
                          // items: AppConstants.defaultUnits.map((unit) {
                          //   return DropdownMenuItem(value: unit, child: Text(unit));
                          // }).toList(),
                          // onChanged: (value) {
                          //   if (value != null) {
                          //     setState(() => _selectedUnit = value);
                          //   }
                          // },
                          requestFocusOnTap: false,
                          label: const Text('Unit'),
                          inputDecorationTheme: const InputDecorationTheme(
                            floatingLabelBehavior: FloatingLabelBehavior.auto,
                          ),
                          onSelected: (value) {
                            if (value != null) {
                              setState(() => _selectedUnit = value);
                            }
                          },
                          initialSelection: _selectedUnit,
                          dropdownMenuEntries: AppConstants.defaultUnits.map((
                            unit,
                          ) {
                            return DropdownMenuEntry(value: unit, label: unit);
                          }).toList(),
                          menuHeight:
                              (mq.size.height - mq.viewInsets.bottom) * 0.5,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            StreamBuilder(
              stream: currencyService.currencyStream,
              builder: (context, asyncSnapshot) {
                final cUI = getCurrencyUIData(asyncSnapshot);

                return TextFormField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: 'Price (per unit)',
                    border: const OutlineInputBorder(),
                    prefixText: '${cUI.currencySymbol} ',
                    floatingLabelBehavior: FloatingLabelBehavior.always,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                );
              },
            ),

            const SizedBox(height: 48),
            // FilledButton.tonalIcon(
            FloatingActionButton.extended(
              // heroTag: 'add_item',
              // extendedPadding: EdgeInsets.symmetric(
              //   // vertical: 200,
              // ).copyWith(left: 20, right: 24),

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
              icon: Padding(
                padding: const EdgeInsets.only(bottom: 4.0),
                child: Icon(
                  isEditing
                      ? PhosphorIcons.floppyDisk(PhosphorIconsStyle.bold)
                      : PhosphorIcons.plus(PhosphorIconsStyle.bold),
                  size: isEditing ? 22 : 22,
                ),
              ),
              extendedIconLabelSpacing: 16,
              // extendedTextStyle: TextStyle(
              //   fontSize: 18,
              //   letterSpacing: 1,
              //   height: 1,
              // ),
              // icon: Icon(PhosphorIcons.keyReturn(PhosphorIconsStyle.bold), size: 24),
              label: Text(
                // 'Add To Cart'.toUpperCase(),
                (isEditing ? 'Save Changes' : 'Add To Cart').toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 18,
                  // height: 1,
                  fontWeight: FontWeight.w600,
                  // letterSpacing: 1,
                ),
              ),
              onPressed: _submit,
              // style: FilledButton.styleFrom(
              //   // alignment: Alignment.bottomCenter,
              //   padding: EdgeInsets.symmetric(vertical: 12),
              //   // fixedSize: const Size.fromHeight(0),
              //   minimumSize: const Size.fromHeight(0),
              //   tapTargetSize: MaterialTapTargetSize.padded,
              // ),
            ),

            // add keyboard height at bottom in landscape mode
            if (MediaQuery.of(context).orientation == Orientation.landscape)
              SizedBox(height: MediaQuery.of(context).viewInsets.bottom),
          ],
        ),
      ),
    );
  }
}
