import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/store_settings_controller.dart';
import '../controllers/backup_controller.dart';
import '../data/backup_repository.dart';

class BackupPage extends StatefulWidget {
  const BackupPage({
    required this.database,
    required this.storeSettings,
    super.key,
  });

  final AppDatabase database;
  final StoreSettingsController storeSettings;

  @override
  State<BackupPage> createState() => _BackupPageState();
}

class _BackupPageState extends State<BackupPage> {
  late final BackupController _controller;

  @override
  void initState() {
    super.initState();
    _controller = BackupController(BackupRepository(widget.database));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _export() async {
    try {
      final bytes = await _controller.exportBackup();
      final filename =
          'dagangin-cadangan-${DateFormat('yyyyMMdd').format(DateTime.now())}.json';
      final result = await SharePlus.instance.share(
        ShareParams(
          title: 'Cadangan Data Dagangin',
          files: [
            XFile.fromData(
              Uint8List.fromList(bytes),
              name: filename,
              mimeType: 'application/json',
            ),
          ],
          fileNameOverrides: [filename],
          sharePositionOrigin: _shareOrigin(),
        ),
      );
      if (!mounted) return;
      final message = switch (result.status) {
        ShareResultStatus.success => 'File cadangan siap dibagikan.',
        ShareResultStatus.dismissed => 'Berbagi dibatalkan.',
        ShareResultStatus.unavailable =>
          'Fitur berbagi tidak tersedia pada perangkat ini.',
      };
      _showMessage(message);
    } catch (error) {
      if (mounted) _showMessage('Gagal mengekspor cadangan: $error');
    }
  }

  Rect? _shareOrigin() {
    final renderObject = context.findRenderObject();
    if (renderObject is RenderBox && renderObject.hasSize) {
      return renderObject.localToGlobal(Offset.zero) & renderObject.size;
    }
    return null;
  }

  Future<void> _import() async {
    try {
      final files = await FilePicker.pickFiles(
        dialogTitle: 'Pilih file cadangan Dagangin',
        type: FileType.custom,
        allowedExtensions: ['json'],
      );
      if (files.isEmpty || !mounted) return;
      if (!await _confirmImport() || !mounted) return;
      final bytes = await files.single.readAsBytes();
      final storeName = await _controller.importBackup(bytes);
      widget.storeSettings.applyImportedName(storeName);
      if (mounted) _showMessage('Cadangan berhasil diimpor.');
    } catch (error) {
      if (mounted) _showMessage('Impor dibatalkan: $error');
    }
  }

  Future<bool> _confirmImport() async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Impor cadangan?'),
          content: const Text(
            'Impor hanya dapat dilakukan sebelum ada transaksi. '
            'Menu dan stok akan mengikuti file cadangan.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Impor'),
            ),
          ],
        ),
      ) ??
      false;

  void _showMessage(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cadangan Data')),
    body: SafeArea(
      child: ListenableBuilder(
        listenable: _controller,
        builder: (context, _) => ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Cadangkan menu, transaksi, stok harian, dan nama usaha ke satu '
              'file. Impor hanya tersedia sebelum transaksi pertama.',
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _controller.isBusy ? null : _export,
              icon: const Icon(Icons.share_outlined),
              label: const Text('Ekspor dan Bagikan'),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              onPressed: _controller.isBusy ? null : _import,
              icon: const Icon(Icons.file_open_outlined),
              label: const Text('Impor Cadangan'),
            ),
          ],
        ),
      ),
    ),
  );
}
