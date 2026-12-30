import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../domain/stock_day.dart';

class StockVariantCard extends StatefulWidget {
  const StockVariantCard({
    required this.variant,
    required this.isSaving,
    required this.onSave,
    required this.saveLabel,
    this.onClear,
    super.key,
  });

  final StockVariantDay variant;
  final bool isSaving;
  final ValueChanged<int> onSave;
  final VoidCallback? onClear;
  final String saveLabel;

  @override
  State<StockVariantCard> createState() => _StockVariantCardState();
}

class _StockVariantCardState extends State<StockVariantCard> {
  late final TextEditingController _quantityController;
  final FocusNode _focusNode = FocusNode();
  String? _error;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text: widget.variant.quantityMade?.toString() ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant StockVariantCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.variant.quantityMade != widget.variant.quantityMade &&
        !_focusNode.hasFocus) {
      _quantityController.text = widget.variant.quantityMade?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _save() {
    final quantity = int.tryParse(_quantityController.text);
    if (quantity == null || quantity < 0) {
      setState(() => _error = 'Masukkan jumlah nol atau lebih');
      return;
    }
    setState(() => _error = null);
    widget.onSave(quantity);
    _focusNode.unfocus();
  }

  @override
  Widget build(BuildContext context) {
    final remaining = widget.variant.remaining;
    final stockInfo = widget.variant.quantityMade == null
        ? 'Stok belum diisi · Terjual ${widget.variant.quantitySold}'
        : 'Terjual ${widget.variant.quantitySold} · '
              '${remaining == 0 ? 'Habis' : 'Sisa $remaining'}';
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            widget.variant.productName,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            stockInfo,
            style: TextStyle(
              color: remaining != null && remaining <= 0
                  ? AppColors.error
                  : AppColors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _quantityController,
                  focusNode: _focusNode,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(
                    labelText: 'Jumlah dibuat',
                    errorText: _error,
                  ),
                  onSubmitted: (_) => _save(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton.filled(
                onPressed: widget.isSaving ? null : _save,
                tooltip:
                    'Simpan stok ${widget.saveLabel.toLowerCase()} '
                    '${widget.variant.productName}',
                icon: widget.isSaving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.save_outlined),
              ),
              if (widget.onClear != null) ...[
                const SizedBox(width: 4),
                IconButton(
                  onPressed: widget.isSaving ? null : widget.onClear,
                  tooltip: 'Kosongkan stok ${widget.variant.productName}',
                  icon: const Icon(Icons.clear),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
