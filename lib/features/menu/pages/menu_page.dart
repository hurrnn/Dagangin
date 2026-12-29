import 'package:flutter/material.dart' hide MenuController;

import '../../../core/database/database.dart';
import '../../../core/utils/store_settings_controller.dart';
import '../../backup/pages/backup_page.dart';
import '../controllers/menu_controller.dart';
import '../domain/menu_page_state.dart';
import '../widgets/menu_form_sheet.dart';
import '../widgets/menu_header.dart';
import '../widgets/menu_item_card.dart';
import '../widgets/menu_state_views.dart';
import '../widgets/store_name_card.dart';
import '../widgets/store_name_sheet.dart';

class MenuPage extends StatefulWidget {
  const MenuPage({
    required this.database,
    required this.storeSettings,
    super.key,
  });

  final AppDatabase database;
  final StoreSettingsController storeSettings;

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  late final MenuController _controller;
  late Stream<MenuPageState> _stateStream;

  @override
  void initState() {
    super.initState();
    _controller = MenuController(widget.database);
    _stateStream = _controller.stateStream;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _retry() {
    setState(() => _stateStream = _controller.stateStream);
  }

  Future<void> _openForm({Product? product}) async {
    await showMenuFormSheet(context, _controller, product: product);
  }

  Future<void> _toggle(Product product) async {
    final error = await _controller.toggleProduct(product);
    if (!mounted) return;
    if (error != null) await _showErrorDialog(error);
  }

  Future<void> _openStoreNameSheet() async {
    await showStoreNameSheet(context, widget.storeSettings);
  }

  void _openBackupPage() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => BackupPage(
          database: widget.database,
          storeSettings: widget.storeSettings,
        ),
      ),
    );
  }

  Widget _backupButton() => Align(
    alignment: Alignment.centerLeft,
    child: OutlinedButton.icon(
      onPressed: _openBackupPage,
      icon: const Icon(Icons.backup_outlined),
      label: const Text('Cadangan Data'),
    ),
  );

  Future<void> _showErrorDialog(String message) async {
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tidak dapat memperbarui menu'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    final bottomListPadding = 96 + ((scale - 1).clamp(0.0, 1.0) * 48);
    return Scaffold(
      body: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => StreamBuilder<MenuPageState>(
          stream: _stateStream,
          builder: (context, snapshot) {
            if (snapshot.hasError) return MenuErrorView(onRetry: _retry);
            if (!snapshot.hasData) return const MenuLoadingView();
            final state = snapshot.data!;
            if (state.products.isEmpty) {
              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                    child: StoreNameCard(
                      controller: widget.storeSettings,
                      onEdit: _openStoreNameSheet,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                    child: _backupButton(),
                  ),
                  Expanded(child: MenuEmptyView(onAdd: () => _openForm())),
                ],
              );
            }
            return CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      children: [
                        StoreNameCard(
                          controller: widget.storeSettings,
                          onEdit: _openStoreNameSheet,
                        ),
                        const SizedBox(height: 8),
                        _backupButton(),
                        const SizedBox(height: 16),
                        MenuHeader(state: state),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 0, 16, bottomListPadding),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: MenuItemCard(
                          product: state.products[index],
                          isSaving: _controller.isProductSaving(
                            state.products[index].id,
                          ),
                          onEdit: () =>
                              _openForm(product: state.products[index]),
                          onToggle: (_) => _toggle(state.products[index]),
                        ),
                      ),
                      childCount: state.products.length,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}
