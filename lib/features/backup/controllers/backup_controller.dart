import 'package:flutter/foundation.dart';

import '../data/backup_repository.dart';

class BackupController extends ChangeNotifier {
  BackupController(this._repository);

  final BackupRepository _repository;
  bool _isBusy = false;

  bool get isBusy => _isBusy;

  Future<T> _run<T>(Future<T> Function() action) async {
    if (_isBusy) throw StateError('Proses cadangan sedang berjalan');
    _isBusy = true;
    notifyListeners();
    try {
      return await action();
    } finally {
      _isBusy = false;
      notifyListeners();
    }
  }

  Future<List<int>> exportBackup() => _run(_repository.exportBackup);

  Future<String> importBackup(List<int> bytes) =>
      _run(() => _repository.importBackup(bytes));
}
