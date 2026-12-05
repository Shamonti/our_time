import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Live "together" timer. Only the start instant is persisted, so it survives
/// the app being killed; elapsed is always recomputed from it.
class TimerController extends ChangeNotifier {
  TimerController(this._prefs) {
    final ms = _prefs.getInt(_key);
    if (ms != null) {
      _startedAt = DateTime.fromMillisecondsSinceEpoch(ms);
      _tick();
    }
  }

  static const _key = 'active_started_at';
  final SharedPreferences _prefs;
  DateTime? _startedAt;
  Timer? _ticker;

  DateTime? get startedAt => _startedAt;
  bool get running => _startedAt != null;
  Duration get elapsed => running ? DateTime.now().difference(_startedAt!) : Duration.zero;

  /// Starts the timer, or moves the start of a running one.
  Future<void> start([DateTime? at]) async {
    _startedAt = at ?? DateTime.now();
    await _prefs.setInt(_key, _startedAt!.millisecondsSinceEpoch);
    _tick();
    notifyListeners();
  }

  Future<void> clear() async {
    _startedAt = null;
    _ticker?.cancel();
    _ticker = null;
    await _prefs.remove(_key);
    notifyListeners();
  }

  void _tick() => _ticker ??= Timer.periodic(const Duration(seconds: 1), (_) => notifyListeners());

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
