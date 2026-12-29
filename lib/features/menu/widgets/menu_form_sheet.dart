import 'package:flutter/material.dart' hide MenuController;
import 'package:flutter/services.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/currency_formatter.dart';
import '../controllers/menu_controller.dart';

Future<bool?> showMenuFormSheet(
  BuildContext context,
  MenuController controller, {
  Product? product,
}) => showModalBottomSheet<bool>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => MenuFormSheet(controller: controller, product: product),
);

class MenuFormSheet extends StatefulWidget {
  const MenuFormSheet({required this.controller, this.product, super.key});

  final MenuController controller;
  final Product? product;

  @override
  State<MenuFormSheet> createState() => _MenuFormSheetState();
}

class _MenuFormSheetState extends State<MenuFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _priceController;
  late final ValueNotifier<int?> _pricePreview;
  String? _nameError;
  String? _priceError;
  String? _formError;

  @override
  void initState() {
    super.initState();
    final product = widget.product;
    _nameController = TextEditingController(text: product?.name ?? '');
    _priceController = TextEditingController(
      text: product == null ? '' : '${product.price}',
    );
    _pricePreview = ValueNotifier(
      widget.controller.parsePrice(_priceController.text),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _priceController.dispose();
    _pricePreview.dispose();
    super.dispose();
  }

  void _onPriceChanged(String value) {
    _pricePreview.value = widget.controller.parsePrice(value);
  }

  Future<void> _save() async {
    setState(() {
      _nameError = widget.controller.validateName(
        _nameController.text,
        excludeProductId: widget.product?.id,
      );
      _priceError = widget.controller.parsePrice(_priceController.text) == null
          ? 'Harga harus berupa bilangan bulat lebih dari nol'
          : null;
      _formError = null;
    });
    if (_nameError != null || _priceError != null) return;

    final error = widget.product == null
        ? await widget.controller.addProduct(
            name: _nameController.text,
            priceText: _priceController.text,
          )
        : await widget.controller.editProduct(
            productId: widget.product!.id,
            name: _nameController.text,
            priceText: _priceController.text,
          );
    if (!mounted) return;
    if (error != null) {
      setState(() => _formError = error);
    } else {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) => AnimatedPadding(
    duration: const Duration(milliseconds: 150),
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SafeArea(
      top: false,
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) => SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                widget.product == null ? 'Tambah Varian' : 'Edit Varian',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _nameController,
                enabled: !widget.controller.isFormSaving,
                decoration: InputDecoration(
                  labelText: 'Nama Varian',
                  hintText: 'Contoh: Mayonnaise',
                  errorText: _nameError,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _priceController,
                enabled: !widget.controller.isFormSaving,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                onChanged: _onPriceChanged,
                decoration: InputDecoration(
                  labelText: 'Harga',
                  prefixText: 'Rp ',
                  errorText: _priceError,
                ),
              ),
              const SizedBox(height: 8),
              ValueListenableBuilder<int?>(
                valueListenable: _pricePreview,
                builder: (context, price, _) => Text(
                  price == null
                      ? 'Masukkan harga lebih dari nol'
                      : 'Akan tampil: ${formatRupiah(price)}',
                  style: const TextStyle(color: AppColors.onSurfaceVariant),
                ),
              ),
              if (_formError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _formError!,
                  style: const TextStyle(color: AppColors.error),
                ),
              ],
              const SizedBox(height: 20),
              FilledButton(
                onPressed: widget.controller.isFormSaving ? null : _save,
                child: Text(
                  widget.controller.isFormSaving ? 'Menyimpan...' : 'Simpan',
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: widget.controller.isFormSaving
                    ? null
                    : () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
