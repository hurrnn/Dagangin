import 'dart:async';

import '../../../core/database/database.dart';
import '../domain/recap_snapshot.dart';

typedef RecapTimerFactory =
    Timer Function(Duration duration, void Function() onDone);

class RecapController {
  RecapController(
    this._database, {
    DateTime Function()? now,
    RecapTimerFactory? scheduleTimer,
  }) : _now = now ?? DateTime.now,
       _scheduleTimer = scheduleTimer ?? _createTimer {
    _day = _normalizeDay(_now());
    _subscribe();
    _scheduleMidnight();
  }

  final AppDatabase _database;
  final DateTime Function() _now;
  final RecapTimerFactory _scheduleTimer;
  final StreamController<RecapSnapshot> _controller =
      StreamController<RecapSnapshot>.broadcast();

  late DateTime _day;
  Timer? _midnightTimer;
  int _generation = 0;
  StreamSubscription<DailyRecap>? _summarySubscription;
  StreamSubscription<List<TopVariant>>? _variantsSubscription;
  StreamSubscription<List<RecapTransaction>>? _historySubscription;
  DailyRecap? _summary;
  List<TopVariant>? _variants;
  List<RecapTransaction>? _history;

  Stream<RecapSnapshot> get stream => _controller.stream;

  void _subscribe() {
    final generation = ++_generation;
    _summary = null;
    _variants = null;
    _history = null;
    _summarySubscription = _database
        .watchDailyRecap(now: _day)
        .listen((value) => _onSummary(value, generation), onError: _onError);
    _variantsSubscription = _database
        .watchTopVariants(now: _day)
        .listen((value) => _onVariants(value, generation), onError: _onError);
    _historySubscription = _database
        .watchRecentTransactions(now: _day)
        .listen((value) => _onHistory(value, generation), onError: _onError);
  }

  void _onSummary(DailyRecap value, int generation) {
    if (generation != _generation) return;
    _summary = value;
    _emitWhenReady();
  }

  void _onVariants(List<TopVariant> value, int generation) {
    if (generation != _generation) return;
    _variants = value;
    _emitWhenReady();
  }

  void _onHistory(List<RecapTransaction> value, int generation) {
    if (generation != _generation) return;
    _history = value;
    _emitWhenReady();
  }

  void _emitWhenReady() {
    final summary = _summary;
    final variants = _variants;
    final history = _history;
    if (summary == null || variants == null || history == null) return;
    if (_controller.isClosed) return;
    _controller.add(
      RecapSnapshot(
        day: _day,
        summary: summary,
        variants: variants,
        transactions: history,
      ),
    );
  }

  void _onError(Object error, StackTrace stackTrace) {
    if (!_controller.isClosed) {
      _controller.addError(error, stackTrace);
    }
  }

  void _scheduleMidnight() {
    final now = _now();
    final nextDay = DateTime(now.year, now.month, now.day + 1);
    _midnightTimer = _scheduleTimer(nextDay.difference(now), () {
      _restart(_normalizeDay(_now()));
    });
  }

  void _restart(DateTime day) {
    _generation++;
    _cancelSubscriptions();
    _midnightTimer?.cancel();
    _day = day;
    _subscribe();
    _scheduleMidnight();
  }

  void _cancelSubscriptions() {
    unawaited(_summarySubscription?.cancel());
    unawaited(_variantsSubscription?.cancel());
    unawaited(_historySubscription?.cancel());
  }

  void dispose() {
    _generation++;
    _cancelSubscriptions();
    _midnightTimer?.cancel();
    unawaited(_controller.close());
  }

  static DateTime _normalizeDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  static Timer _createTimer(Duration duration, void Function() onDone) =>
      Timer(duration, onDone);
}
