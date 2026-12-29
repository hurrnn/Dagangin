import 'package:flutter/material.dart';

import '../../../core/constants/app_constants.dart';

class RecapLoadingView extends StatelessWidget {
  const RecapLoadingView({super.key});

  @override
  Widget build(BuildContext context) =>
      const Center(child: CircularProgressIndicator());
}

class RecapErrorView extends StatelessWidget {
  const RecapErrorView({super.key});

  @override
  Widget build(BuildContext context) => const Center(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.error_outline, color: AppColors.error, size: 40),
        SizedBox(height: 12),
        Text('Rekap gagal dimuat'),
      ],
    ),
  );
}
