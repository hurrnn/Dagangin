import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/database/database.dart';
import '../../../core/utils/store_settings_controller.dart';
import '../controllers/pos_controller.dart';
import '../widgets/cart_bottom_bar.dart';
import '../widgets/payment_sheet.dart';
import '../widgets/product_section.dart';

class PosPage extends StatefulWidget {
  const PosPage({
    required this.database,
    required this.storeSettings,
    super.key,
  });

  final AppDatabase database;
  final StoreSettingsController storeSettings;

  @override
  State<PosPage> createState() => _PosPageState();
}

class _PosPageState extends State<PosPage> {
  late final PosController _controller;
  late final Stream<List<Product>> _products;
  late final String _dateLabel;

  @override
  void initState() {
    super.initState();
    _controller = PosController(widget.database);
    _controller.addListener(_onControllerChanged);
    _products = widget.database.watchActiveProducts();
    _dateLabel = DateFormat('EEEE, d MMMM y', 'id_ID').format(DateTime.now());
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _controller.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    final message = _controller.syncMessage;
    if (message == null) return;
    _controller.clearSyncMessage();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Keranjang diperbarui'),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('OK'),
            ),
          ],
        ),
      );
    });
  }

  void _openPaymentSheet() {
    showPaymentSheet(context, _controller);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) => Scaffold(
        body: Column(
          children: [
            Expanded(
              child: StreamBuilder<List<Product>>(
                stream: _products,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text('Produk gagal dimuat'));
                  }
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return CustomScrollView(
                    slivers: [
                      SliverAppBar(
                        pinned: true,
                        toolbarHeight: 72,
                        backgroundColor: AppColors.surfaceCard,
                        title: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ValueListenableBuilder<String>(
                              valueListenable: widget.storeSettings.storeName,
                              builder: (context, storeName, _) => Text(
                                storeName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineSmall,
                              ),
                            ),
                            Text(
                              _dateLabel,
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          ],
                        ),
                        actions: [
                          Container(
                            margin: const EdgeInsets.only(right: 16),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.accentContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Text('Buka'),
                          ),
                        ],
                      ),
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        sliver: SliverToBoxAdapter(
                          child: ProductSection(
                            products: snapshot.data!,
                            controller: _controller,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            CartBottomBar(
              itemCount: _controller.totalItems,
              totalAmount: _controller.totalAmount,
              onPay: _openPaymentSheet,
            ),
          ],
        ),
      ),
    );
  }
}
