import 'package:flutter/material.dart';

import '../data/product_repository.dart';
import '../models/ledger_totals.dart';
import '../models/product.dart';
import '../utils/formatters.dart';
import '../widgets/product_card.dart';
import '../widgets/summary_card.dart';
import 'product_form_screen.dart';

enum _StockFilter { all, inStock, soldOut }

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ProductRepository _repository = ProductRepository();
  final TextEditingController _searchController = TextEditingController();

  List<Product> _products = const [];
  LedgerTotals _totals = LedgerTotals.empty;
  bool _isLoading = true;
  String _query = '';
  _StockFilter _filter = _StockFilter.all;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    try {
      final products = await _repository.fetchAll();
      final totals = await _repository.fetchTotals();
      if (!mounted) return;
      setState(() {
        _products = products;
        _totals = totals;
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _isLoading = false);
      _showMessage('Could not load data: $error');
    }
  }

  List<Product> get _visibleProducts {
    final query = _query.trim().toLowerCase();
    return _products.where((product) {
      final matchesQuery =
          query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.company.toLowerCase().contains(query);
      final matchesFilter = switch (_filter) {
        _StockFilter.all => true,
        _StockFilter.inStock => product.remaining > 0,
        _StockFilter.soldOut => product.isSoldOut,
      };
      return matchesQuery && matchesFilter;
    }).toList();
  }

  Future<void> _openForm([Product? product]) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => ProductFormScreen(product: product)),
    );
    if (saved != true) return;
    await _loadData();
    if (!mounted) return;
    _showMessage(product == null ? 'Product added' : 'Product updated');
  }

  Future<void> _confirmDelete(Product product) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete product?'),
        content: Text(
          '"${product.name}" and its purchase and sales records will be '
          'removed. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(dialogContext).colorScheme.error,
              foregroundColor: Theme.of(dialogContext).colorScheme.onError,
            ),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || product.id == null) return;

    try {
      await _repository.delete(product.id!);
      await _loadData();
      if (!mounted) return;
      _showMessage('"${product.name}" deleted');
    } catch (error) {
      if (!mounted) return;
      _showMessage('Could not delete product: $error');
    }
  }

  Future<void> _recordSale(Product product) async {
    final units = await showDialog<int>(
      context: context,
      builder: (_) => _RecordSaleDialog(product: product),
    );
    if (units == null || units <= 0) return;

    try {
      await _repository.update(
        product.copyWith(soldQuantity: product.soldQuantity + units),
      );
      await _loadData();
      if (!mounted) return;
      _showMessage('Recorded sale of $units × ${product.name}');
    } catch (error) {
      if (!mounted) return;
      _showMessage('Could not record sale: $error');
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _filter = _StockFilter.all;
    });
  }

  @override
  Widget build(BuildContext context) {
    final visibleProducts = _visibleProducts;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Product Ledger'),
        actions: [
          IconButton(
            onPressed: _loadData,
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh),
          ),
          const SizedBox(width: 4),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add product'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: CustomScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    sliver: SliverToBoxAdapter(
                      child: _buildHeader(context),
                    ),
                  ),
                  if (visibleProducts.isEmpty)
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: _buildEmptyState(context),
                    )
                  else
                    SliverPadding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 96),
                      sliver: SliverList.builder(
                        itemCount: visibleProducts.length,
                        itemBuilder: (context, index) {
                          final product = visibleProducts[index];
                          return ProductCard(
                            product: product,
                            onEdit: () => _openForm(product),
                            onDelete: () => _confirmDelete(product),
                            onRecordSale: () => _recordSale(product),
                          );
                        },
                      ),
                    ),
                ],
              ),
            ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    final profitColor = _totals.totalProfit < 0
        ? theme.colorScheme.error
        : Colors.teal.shade600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LayoutBuilder(
          builder: (context, constraints) {
            final columns = constraints.maxWidth >= 960 ? 4 : 2;
            const spacing = 12.0;
            final width =
                (constraints.maxWidth - spacing * (columns - 1)) / columns;

            return Wrap(
              spacing: spacing,
              runSpacing: spacing,
              children: [
                SizedBox(
                  width: width,
                  child: SummaryCard(
                    icon: Icons.shopping_cart_outlined,
                    label: 'Total bought',
                    value: formatMoney(_totals.totalBought),
                    caption: '${formatUnits(_totals.totalUnits)} purchased',
                    color: Colors.deepOrange,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: SummaryCard(
                    icon: Icons.point_of_sale_outlined,
                    label: 'Total sold',
                    value: formatMoney(_totals.totalSold),
                    caption: '${formatUnits(_totals.totalSoldUnits)} sold',
                    color: Colors.green.shade700,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: SummaryCard(
                    icon: _totals.totalProfit < 0
                        ? Icons.trending_down
                        : Icons.trending_up,
                    label: 'Profit',
                    value: formatMoney(_totals.totalProfit),
                    caption: 'From sold units',
                    color: profitColor,
                  ),
                ),
                SizedBox(
                  width: width,
                  child: SummaryCard(
                    icon: Icons.inventory_2_outlined,
                    label: 'Stock value',
                    value: formatMoney(_totals.totalStockValue),
                    caption:
                        '${formatUnits(_totals.totalRemainingUnits)} in stock',
                    color: Colors.blue.shade700,
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: 18),
        TextField(
          controller: _searchController,
          onChanged: (value) => setState(() => _query = value),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search by product or company',
            prefixIcon: const Icon(Icons.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _query = '');
                    },
                    icon: const Icon(Icons.close),
                  ),
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: [
            _buildFilterChip('All', _StockFilter.all),
            _buildFilterChip('In stock', _StockFilter.inStock),
            _buildFilterChip('Sold out', _StockFilter.soldOut),
          ],
        ),
      ],
    );
  }

  Widget _buildFilterChip(String label, _StockFilter filter) {
    return ChoiceChip(
      label: Text(label),
      selected: _filter == filter,
      onSelected: (_) => setState(() => _filter = filter),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final theme = Theme.of(context);
    final hasProducts = _products.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 24, 32, 96),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            hasProducts ? Icons.search_off : Icons.inventory_2_outlined,
            size: 56,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: 16),
          Text(
            hasProducts ? 'No matching products' : 'No products yet',
            style: theme.textTheme.titleMedium,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            hasProducts
                ? 'Try a different search or filter.'
                : 'Add your first product to start tracking purchases, '
                      'sales and profit.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          if (hasProducts)
            OutlinedButton.icon(
              onPressed: _clearFilters,
              icon: const Icon(Icons.filter_alt_off_outlined),
              label: const Text('Clear filters'),
            )
          else
            FilledButton.icon(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add your first product'),
            ),
        ],
      ),
    );
  }
}

class _RecordSaleDialog extends StatefulWidget {
  const _RecordSaleDialog({required this.product});

  final Product product;

  @override
  State<_RecordSaleDialog> createState() => _RecordSaleDialogState();
}

class _RecordSaleDialogState extends State<_RecordSaleDialog> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController(text: '1');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop(int.parse(_controller.text.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.product.remaining;

    return AlertDialog(
      title: const Text('Record sale'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('How many units of "${widget.product.name}" did you sell?'),
            const SizedBox(height: 16),
            TextFormField(
              controller: _controller,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Units sold',
                helperText: '${formatUnits(remaining)} in stock',
                border: const OutlineInputBorder(),
              ),
              validator: (value) {
                final units = int.tryParse(value?.trim() ?? '');
                if (units == null) return 'Enter a whole number';
                if (units <= 0) return 'Must be at least 1';
                if (units > remaining) return 'Only $remaining available';
                return null;
              },
              onFieldSubmitted: (_) => _submit(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _submit, child: const Text('Record sale')),
      ],
    );
  }
}
