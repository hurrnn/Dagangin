import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../controllers/recap_controller.dart';
import '../domain/recap_snapshot.dart';
import '../widgets/recap_content.dart';
import '../widgets/recap_state_views.dart';
import '../widgets/transaction_detail_sheet.dart';

class RecapPage extends StatefulWidget {
  const RecapPage({required this.database, super.key});

  final AppDatabase database;

  @override
  State<RecapPage> createState() => _RecapPageState();
}

class _RecapPageState extends State<RecapPage> {
  late final RecapController _controller;

  @override
  void initState() {
    super.initState();
    _controller = RecapController(widget.database);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _openTransaction(int transactionId) async {
    final deleted = await showTransactionDetailSheet(
      context,
      widget.database,
      transactionId,
    );
    if (deleted == true && mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: StreamBuilder<RecapSnapshot>(
      stream: _controller.stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) return const RecapErrorView();
        if (!snapshot.hasData) return const RecapLoadingView();
        final recap = snapshot.data!;
        if (recap.summary.transactionCount == 0) {
          return RecapEmptyView(day: recap.day);
        }
        return RecapContent(
          snapshot: recap,
          onTransactionTap: _openTransaction,
        );
      },
    ),
  );
}
