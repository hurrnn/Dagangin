import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/database/database.dart';
import '../controllers/stock_controller.dart';
import '../domain/stock_day.dart';
import '../domain/stock_date_selection.dart';
import '../widgets/stock_summary_card.dart';
import '../widgets/stock_variant_card.dart';

class StockPage extends StatefulWidget {
  const StockPage({required this.database, super.key});

  final AppDatabase database;

  @override
  State<StockPage> createState() => _StockPageState();
}

class _StockPageState extends State<StockPage> {
  late final StockController _controller;

  @override
  void initState() {
    super.initState();
    _controller = StockController(widget.database);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save(StockDay day, int productId, int quantity) async {
    try {
      await _controller.saveQuantityMade(
        productId: productId,
        day: day.date,
        quantity: quantity,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal menyimpan stok: $error')));
    }
  }

  Future<void> _clear(StockDay day, int productId) async {
    try {
      await _controller.clearQuantityMade(productId: productId, day: day.date);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal mengosongkan stok: $error')));
    }
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: _controller,
    builder: (context, _) => Scaffold(
      appBar: AppBar(title: Text(_controller.selection.pageTitle)),
      body: SafeArea(
        child: StreamBuilder<StockDay>(
          stream: _controller.day,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text('Stok gagal dimuat: ${snapshot.error}'),
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final day = snapshot.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                SegmentedButton<StockDateSelection>(
                  segments: const [
                    ButtonSegment(
                      value: StockDateSelection.today,
                      label: Text('Hari ini'),
                    ),
                    ButtonSegment(
                      value: StockDateSelection.tomorrow,
                      label: Text('Besok'),
                    ),
                  ],
                  selected: {_controller.selection},
                  onSelectionChanged: (selection) =>
                      _controller.selectDate(selection.first),
                ),
                const SizedBox(height: 12),
                Text(
                  DateFormat('EEEE, d MMMM y', 'id_ID').format(day.date),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                StockSummaryCard(day: day),
                const SizedBox(height: 16),
                for (final variant in day.variants) ...[
                  StockVariantCard(
                    key: ValueKey('${day.date}-${variant.productId}'),
                    variant: variant,
                    isSaving: _controller.isSaving(variant.productId),
                    saveLabel: _controller.selection.label,
                    onSave: (quantity) =>
                        _save(day, variant.productId, quantity),
                    onClear: variant.quantityMade == null
                        ? null
                        : () => _clear(day, variant.productId),
                  ),
                  const SizedBox(height: 8),
                ],
                const SizedBox(height: 16),
              ],
            );
          },
        ),
      ),
    ),
  );
}
