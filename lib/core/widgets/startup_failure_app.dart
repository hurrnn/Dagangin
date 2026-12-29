import 'package:flutter/material.dart';

class StartupFailureApp extends StatelessWidget {
  const StartupFailureApp({required this.error, super.key});

  final Object error;

  @override
  Widget build(BuildContext context) => MaterialApp(
    home: Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Data lokal gagal dibuka atau dimigrasikan.',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              const Text(
                'Jangan hapus instalasi atau data aplikasi. Simpan pesan teknis '
                'berikut untuk pemeriksaan:',
              ),
              const SizedBox(height: 8),
              SelectableText(error.toString()),
            ],
          ),
        ),
      ),
    ),
  );
}
