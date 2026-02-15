import 'dart:convert';
import 'package:flutter/material.dart';
import '../app/app_config.dart';
import '../models/models.dart';
import '../services/encrypted_store.dart';
import '../services/steps_service.dart';

class AppState extends ChangeNotifier {
  static const _kProfile = "profile";
  static const _kMeals = "meals";
  static const _kWeights = "weights";
  static const _kBehavior = "behavior";
  static const _kNudges = "nudges";
  static const _kSettings = "settings";
  static const _kApiBaseUrl = "api_base_url";

  UserProfile profile = const UserProfile(age: 30, heightCm: 170, weightKg: 80, goalWeightKg: 75, activityLevel: ActivityLevel.light, sex: "male");
  List<MealLog> meals = [];
  List<WeightLog> weights = [];
  BehaviorProfile behavior = BehaviorProfile.defaults();
  List<NudgeLog> nudges = [];
  bool aiLoggingEnabled = true;
  String apiBaseUrl = AppConfig.defaultApiBaseUrl;

  final StepsService stepsService = StepsService();

  Future<void> init() async {
    profile = await EncryptedStore.getJson<UserProfile>(_kProfile, profile, (o) => UserProfile.fromJson(Map<String,dynamic>.from(o as Map)));
    meals = await EncryptedStore.getJson<List<MealLog>>(_kMeals, [], (o) {
      final list = (o as List?) ?? [];
      return list.map((e) => MealLog.fromJson(Map<String,dynamic>.from(e))).toList();
    });
    weights = await EncryptedStore.getJson<List<WeightLog>>(_kWeights, [], (o) {
      final list = (o as List?) ?? [];
      return list.map((e) => WeightLog.fromJson(Map<String,dynamic>.from(e))).toList();
    });
    behavior = await EncryptedStore.getJson<BehaviorProfile>(_kBehavior, behavior, (o) => BehaviorProfile.fromJson(Map<String,dynamic>.from(o as Map)));
    nudges = await EncryptedStore.getJson<List<NudgeLog>>(_kNudges, [], (o) {
      final list = (o as List?) ?? [];
      return list.map((e) => NudgeLog.fromJson(Map<String,dynamic>.from(e))).toList();
    });
    aiLoggingEnabled = await EncryptedStore.getJson<bool>(_kSettings, true, (o) => (o as bool?) ?? true);
    apiBaseUrl = await EncryptedStore.getJson<String>(_kApiBaseUrl, apiBaseUrl, (o) => (o ?? apiBaseUrl).toString());

    await stepsService.start();
    notifyListeners();
  }

  Future<void> setApiBaseUrl(String url) async {
    apiBaseUrl = url;
    await EncryptedStore.setJson(_kApiBaseUrl, url);
    notifyListeners();
  }

  Future<void> setProfile(UserProfile p) async {
    profile = p;
    await EncryptedStore.setJson(_kProfile, p.toJson());
    notifyListeners();
  }

  Future<void> setAiLogging(bool enabled) async {
    aiLoggingEnabled = enabled;
    await EncryptedStore.setJson(_kSettings, enabled);
    notifyListeners();
  }

  Future<void> addMeal(MealLog m) async {
    meals = [m, ...meals];
    await EncryptedStore.setJson(_kMeals, meals.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  Future<void> upsertWeight(WeightLog w) async {
    weights = [...weights.where((x) => x.dateISO != w.dateISO), w]..sort((a,b)=>a.dateISO.compareTo(b.dateISO));
    await EncryptedStore.setJson(_kWeights, weights.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  Future<void> addNudge(NudgeLog n) async {
    nudges = [n, ...nudges];
    await EncryptedStore.setJson(_kNudges, nudges.map((e) => e.toJson()).toList());
    notifyListeners();
  }

  Future<void> resetAll() async {
    await EncryptedStore.delete(_kProfile);
    await EncryptedStore.delete(_kMeals);
    await EncryptedStore.delete(_kWeights);
    await EncryptedStore.delete(_kBehavior);
    await EncryptedStore.delete(_kNudges);
    await EncryptedStore.delete(_kSettings);
    // keep api base url
    meals = [];
    weights = [];
    behavior = BehaviorProfile.defaults();
    nudges = [];
    aiLoggingEnabled = true;
    notifyListeners();
  }
}

class AppStateProvider extends StatefulWidget {
  final Widget child;
  const AppStateProvider({super.key, required this.child});

  static AppState of(BuildContext context) {
    final inh = context.dependOnInheritedWidgetOfExactType<_AppStateInherited>();
    if (inh == null) throw Exception("AppStateProvider missing");
    return inh.state;
  }

  @override
  State<AppStateProvider> createState() => _AppStateProviderState();
}

class _AppStateProviderState extends State<AppStateProvider> {
  final state = AppState();

  @override
  void initState() {
    super.initState();
    state.init();
  }

  @override
  void dispose() {
    state.stepsService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return _AppStateInherited(state: state, child: AnimatedBuilder(
      animation: state,
      builder: (_, __) => widget.child,
    ));
  }
}

class _AppStateInherited extends InheritedWidget {
  final AppState state;
  const _AppStateInherited({required this.state, required super.child});

  @override
  bool updateShouldNotify(covariant _AppStateInherited oldWidget) => true;
}
