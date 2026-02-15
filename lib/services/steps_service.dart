import 'dart:async';
import 'package:pedometer/pedometer.dart';
import '../utils/date_utils.dart';
import 'encrypted_store.dart';

class StepsService {
  static const _kStepsBaseline = "steps_baseline";
  static const _kStepsLastDate = "steps_last_date";
  static const _kStepsToday = "steps_today";

  StreamSubscription<StepCount>? _sub;
  int _todaySteps = 0;

  int get todaySteps => _todaySteps;

  Future<void> start() async {
    _sub?.cancel();
    _sub = Pedometer.stepCountStream.listen((event) async {
      await _onStepCount(event.steps);
    }, onError: (_) {});
    await _loadToday();
  }

  Future<void> _loadToday() async {
    final today = isoToday();
    final lastDate = await EncryptedStore.getJson<String>(_kStepsLastDate, "", (o) => (o ?? "").toString());
    if (lastDate != today) {
      // reset baseline on new day
      await EncryptedStore.setJson(_kStepsLastDate, today);
      await EncryptedStore.setJson(_kStepsBaseline, 0);
      await EncryptedStore.setJson(_kStepsToday, 0);
      _todaySteps = 0;
    } else {
      _todaySteps = await EncryptedStore.getJson<int>(_kStepsToday, 0, (o) => (o as num?)?.toInt() ?? 0);
    }
  }

  Future<void> _onStepCount(int stepsSinceBoot) async {
    final today = isoToday();
    final lastDate = await EncryptedStore.getJson<String>(_kStepsLastDate, "", (o) => (o ?? "").toString());
    if (lastDate != today) {
      await EncryptedStore.setJson(_kStepsLastDate, today);
      await EncryptedStore.setJson(_kStepsBaseline, stepsSinceBoot);
      await EncryptedStore.setJson(_kStepsToday, 0);
      _todaySteps = 0;
      return;
    }

    int baseline = await EncryptedStore.getJson<int>(_kStepsBaseline, 0, (o) => (o as num?)?.toInt() ?? 0);
    if (baseline == 0) {
      baseline = stepsSinceBoot;
      await EncryptedStore.setJson(_kStepsBaseline, baseline);
    }
    final todaySteps = (stepsSinceBoot - baseline).clamp(0, 200000);
    _todaySteps = todaySteps;
    await EncryptedStore.setJson(_kStepsToday, todaySteps);
  }

  Future<void> dispose() async {
    await _sub?.cancel();
    _sub = null;
  }
}
