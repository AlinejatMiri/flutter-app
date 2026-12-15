import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/product_repository.dart';
import '../models/product.dart';
import '../utils/formatters.dart';

class ProductFormScreen extends StatefulWidget {
  const ProductFormScreen({super.key, this.product});

  /// When null the screen adds a new product, otherwise it edits [product].
  final Product? product;

  bool get isEditing => product != null;

  @override
  State<ProductFormScreen> createState() => _ProductFormScreenState();
}

class _ProductFormScreenState extends State<ProductFormScreen> {
  final ProductRepository _repository = ProductRepository();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _companyController;
  late final TextEditingController _buyPriceController;
  late final TextEditingController _sellPriceController;
  late final TextEditingController _quantityController;
  late final TextEditingController _soldQuantityController;

  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _companyController = TextEditingController(text: product?.company ?? '');
    _buyPriceController = TextEditingController(
      text: product == null ? '' : _editableNumber(product.buyPrice),
    );
    _sellPriceController = TextEditingController(
      text: product == null ? '' : _editableNumber(product.sellPrice),
    );
    _quantityController = TextEditingController(
      text: (product?.quantity ?? 1).toString(),
    );
    _soldQuantityController = TextEditingController(
      text: (product?.soldQuantity ?? 0).toString(),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _buyPriceController.dispose();
    _sellPriceController.dispose();
    _quantityController.dispose();
    _soldQuantityController.dispose();
    super.dispose();
  }

  static String _editableNumber(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toString();
  }

  double? _parsePrice(String value) => double.tryParse(value.trim());

  int? _parseCount(String value) => int.tryParse(value.trim());

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);

    final product = Product(
      id: widget.product?.id,
      name: _nameController.text.trim(),
      company: _companyController.text.trim(),
      buyPrice: _parsePrice(_buyPriceController.text)!,
      sellPrice: _parsePrice(_sellPriceController.text)!,
      quantity: _parseCount(_quantityController.text)!,
      soldQuantity: _parseCount(_soldQuantityController.text) ?? 0,
      createdAt: widget.product?.createdAt,
      updatedAt: widget.product?.updatedAt,
    );

    try {
      if (widget.product == null) {
        await _repository.insert(product);
      } else {
        await _repository.update(product);
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save product: $error')),
      );
    }
  }

  String? _required(String? value, String label) {
    if (value == null || value.trim().isEmpty) return '$label is required';
    return null;
  }

  String? _priceValidator(String? value, String label) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return '$label is required';
    final price = double.tryParse(text);
    if (price == null) return 'Enter a valid number';
    if (price < 0) return '$label cannot be negative';
    return null;
  }

  String? _quantityValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return 'Quantity is required';
    final quantity = int.tryParse(text);
    if (quantity == null) return 'Enter a whole number';
    if (quantity < 1) return 'Must be at least 1';
    return null;
  }

  String? _soldValidator(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final sold = int.tryParse(text);
    if (sold == null) return 'Enter a whole number';
    if (sold < 0) return 'Cannot be negative';
    final quantity = _parseCount(_quantityController.text);
    if (quantity != null && sold > quantity) {
      return 'Cannot exceed the bought quantity ($quantity)';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit product' : 'Add product'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
          children: [
            Text(
              'Product details',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _nameController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Product name',
                hintText: 'e.g. Wireless mouse',
                prefixIcon: Icon(Icons.inventory_2_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) => _required(value, 'Product name'),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _companyController,
              textInputAction: TextInputAction.next,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Company',
                hintText: 'e.g. Logitech',
                prefixIcon: Icon(Icons.business_outlined),
                border: OutlineInputBorder(),
              ),
              validator: (value) => _required(value, 'Company'),
            ),
            const SizedBox(height: 24),
            Text(
              'Prices per unit',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _buyPriceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Buy price',
                      prefixText: '$kCurrencySymbol ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _priceValidator(value, 'Buy price'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _sellPriceController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                    ],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Sell price',
                      prefixText: '$kCurrencySymbol ',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) =>
                        _priceValidator(value, 'Sell price'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            Text(
              'Stock',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _quantityController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(
                      labelText: 'Quantity bought',
                      border: OutlineInputBorder(),
                    ),
                    validator: _quantityValidator,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _soldQuantityController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.done,
                    onChanged: (_) => setState(() {}),
                    onFieldSubmitted: (_) => _save(),
                    decoration: const InputDecoration(
                      labelText: 'Quantity sold',
                      helperText: '0 if none yet',
                      border: OutlineInputBorder(),
                    ),
                    validator: _soldValidator,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildPreview(context),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _save,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(
                widget.isEditing ? 'Save changes' : 'Save product',
              ),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreview(BuildContext context) {
    final theme = Theme.of(context);
    final buyPrice = _parsePrice(_buyPriceController.text);
    final sellPrice = _parsePrice(_sellPriceController.text);
    final quantity = _parseCount(_quantityController.text);
    final soldInput = _parseCount(_soldQuantityController.text) ?? 0;

    if (buyPrice == null ||
        sellPrice == null ||
        quantity == null ||
        quantity < 1) {
      return const SizedBox.shrink();
    }

    final sold = soldInput.clamp(0, quantity);
    final totalBought = buyPrice * quantity;
    final totalSold = sellPrice * sold;
    final profit = (sellPrice - buyPrice) * sold;
    final profitColor = profit < 0
        ? theme.colorScheme.error
        : Colors.teal.shade600;

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.5),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Summary',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 12),
            _PreviewRow(
              label: 'Total cost of $quantity bought',
              value: formatMoney(totalBought),
            ),
            const SizedBox(height: 8),
            _PreviewRow(
              label: 'Revenue from $sold sold',
              value: formatMoney(totalSold),
            ),
            const Divider(height: 24),
            _PreviewRow(
              label: 'Profit from sold units',
              value: formatMoney(profit),
              valueColor: profitColor,
              isStrong: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isStrong = false,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool isStrong;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = isStrong
        ? theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: valueColor,
          )
        : theme.textTheme.bodyMedium?.copyWith(color: valueColor);

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(value, style: style),
      ],
    );
  }
}
