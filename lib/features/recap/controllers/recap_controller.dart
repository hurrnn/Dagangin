import 'dart:async';

import '../../../core/database/database.dart';
import '../data/recap_queries.dart';
import '../domain/recap_models.dart';
import '../domain/recap_period.dart';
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
    _anchor = _normalizeDay(_now());
    _lastToday = _anchor;
    _subscribe();
    _scheduleMidnight();
  }

  final AppDatabase _database;
  final DateTime Function() _now;
  final RecapTimerFactory _scheduleTimer;
  final StreamController<RecapSnapshot> _controller =
      StreamController<RecapSnapshot>.broadcast();

  late DateTime _anchor;
  late DateTime _lastToday;
  RecapPeriod _period = RecapPeriod.daily;
  Timer? _midnightTimer;
  int _generation = 0;
  StreamSubscription<RecapSummary>? _summarySubscription;
  StreamSubscription<List<TopVariant>>? _variantsSubscription;
  StreamSubscription<List<RecapTransaction>>? _historySubscription;
  StreamSubscription<List<RecapDayRevenue>>? _revenueSubscription;
  RecapSummary? _summary;
  List<TopVariant>? _variants;
  List<RecapTransaction>? _history;
  List<RecapDayRevenue>? _dailyRevenue;

  Stream<RecapSnapshot> get stream => _controller.stream;
  RecapPeriod get period => _period;
  RecapPeriodRange get range => RecapPeriodRange.forPeriod(_period, _anchor);
  bool get canGoNext => range.canMoveForward(_period, _now());

  void selectPeriod(RecapPeriod period) {
    if (_period == period) return;
    _period = period;
    _restart(_anchor);
  }

  void previous() => _restart(range.move(_period, -1).start);

  void next() {
    if (canGoNext) _restart(range.move(_period, 1).start);
  }

  void _subscribe() {
    final generation = ++_generation;
    _summary = null;
    _variants = null;
    _history = null;
    _dailyRevenue = null;
    final selectedRange = range;
    _summarySubscription = _database
        .watchRecapSummary(selectedRange)
        .listen((value) => _onSummary(value, generation), onError: _onError);
    _variantsSubscription = _database
        .watchTopVariants(selectedRange)
        .listen((value) => _onVariants(value, generation), onError: _onError);
    _historySubscription = _database
        .watchPeriodTransactions(selectedRange)
        .listen((value) => _onHistory(value, generation), onError: _onError);
    _revenueSubscription = _database
        .watchDailyRevenue(selectedRange)
        .listen(
          (value) => _onDailyRevenue(value, generation),
          onError: _onError,
        );
  }

  void _onSummary(RecapSummary value, int generation) {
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

  void _onDailyRevenue(List<RecapDayRevenue> value, int generation) {
    if (generation != _generation) return;
    _dailyRevenue = value;
    _emitWhenReady();
  }

  void _emitWhenReady() {
    final summary = _summary;
    final variants = _variants;
    final history = _history;
    final dailyRevenue = _dailyRevenue;
    if (summary == null ||
        variants == null ||
        history == null ||
        dailyRevenue == null) {
      return;
    }
    if (_controller.isClosed) return;
    _controller.add(
      RecapSnapshot(
        period: _period,
        range: range,
        summary: summary,
        variants: variants,
        transactions: history,
        dailyRevenue: dailyRevenue,
        canGoNext: canGoNext,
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
      final today = _normalizeDay(_now());
      final wasCurrentPeriod =
          range.start == RecapPeriodRange.forPeriod(_period, _lastToday).start;
      _lastToday = today;
      _restart(wasCurrentPeriod ? today : _anchor);
    });
  }

  void _restart(DateTime anchor) {
    _generation++;
    _cancelSubscriptions();
    _midnightTimer?.cancel();
    _anchor = _normalizeDay(anchor);
    _subscribe();
    _scheduleMidnight();
  }

  void _cancelSubscriptions() {
    unawaited(_summarySubscription?.cancel());
    unawaited(_variantsSubscription?.cancel());
    unawaited(_historySubscription?.cancel());
    unawaited(_revenueSubscription?.cancel());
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
