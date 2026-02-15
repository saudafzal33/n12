import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../utils/date_utils.dart';
import '../../services/movement_engine.dart';
import '../../services/weekly_engine.dart';
import '../widgets/card_section.dart';
import '../../services/notifications_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _notifsInit = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_notifsInit) {
      _notifsInit = true;
      NotificationsService.init().catchError((_) {});
      _maybeNudge();
    }
  }

  void _maybeNudge() async {
    final s = AppStateProvider.of(context);
    final today = isoToday();
    final now = DateTime.now();

    // 8-9 PM window
    if (now.hour < 20 || now.hour >= 21) return;

    final caloriesToday = s.meals.where((m) => m.dateISO == today).fold<double>(0, (a,b)=>a+b.calories).round();
    final movement = calorieToMovement(s.profile, caloriesToday.toDouble());
    final weekStart = weekStartISO();
    final weeklyTargetSum = movement.calorieTarget * 7;
    final weeklyCalories = s.meals.where((m) => m.dateISO.compareTo(weekStart) >= 0).fold<int>(0, (a,b)=>a+b.calories.round());
    final weekly = weeklyDeficitGate(weeklyTargetSum, weeklyCalories);

    final stepsToday = s.stepsService.todaySteps;
    final stepTarget = s.behavior.dynamicStepTarget;

    final overCalories = caloriesToday > movement.calorieTarget;
    final underSteps = stepsToday < stepTarget;

    if (!overCalories && !underSteps) return;
    if (weekly.sufficient) return;

    final sentToday = s.nudges.any((n) => n.dateISO == today && n.decision == "sent");
    if (sentToday) return;

    final ignored7d = s.nudges.take(7).where((n) => n.userAction == "ignored").length;
    if (ignored7d >= 3) return;

    await NotificationsService.showNow("NutriWalk AI", "Gentle nudge: ~${movement.steps} extra steps (~${movement.minutes} min) can balance today.");
    await s.addNudge(NudgeLog(id: DateTime.now().millisecondsSinceEpoch.toString(), dateISO: today, decision: "sent", userAction: "unknown"));
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStateProvider.of(context);
    final today = isoToday();

    final caloriesToday = s.meals.where((m) => m.dateISO == today).fold<double>(0, (a,b)=>a+b.calories);
    final movement = calorieToMovement(s.profile, caloriesToday);

    final weekStart = weekStartISO();
    final weeklyTargetSum = movement.calorieTarget * 7;
    final weeklyCalories = s.meals.where((m) => m.dateISO.compareTo(weekStart) >= 0).fold<int>(0, (a,b)=>a+b.calories.round());
    final weekly = weeklyDeficitGate(weeklyTargetSum, weeklyCalories);

    return Scaffold(
      appBar: AppBar(title: const Text("NutriWalk AI")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          CardSection(
            title: "Today",
            children: [
              Text("Calories eaten: ${caloriesToday.round()}"),
              const SizedBox(height: 6),
              Text("Steps today: ${s.stepsService.todaySteps} (target ${s.behavior.dynamicStepTarget})"),
              const SizedBox(height: 6),
              Text("Weekly deficit: ${weekly.weeklyDeficit} kcal"),
              Text(weekly.advisory, style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
          CardSection(
            title: "Calorie → Movement suggestion",
            children: [
              Text("Calorie target: ${movement.calorieTarget} kcal"),
              Text("Surplus today: ${movement.surplus} kcal"),
              Text("Suggested: ${movement.steps} steps (~${movement.minutes} min, ${movement.km} km)"),
              Text("Not a punishment system. You’re welcome.", style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              FilledButton.tonal(onPressed: ()=>Navigator.pushNamed(context, "/meal"), child: const Text("Log Meal (Photo)")),
              FilledButton.tonal(onPressed: ()=>Navigator.pushNamed(context, "/weight"), child: const Text("Log Weight")),
              FilledButton.tonal(onPressed: ()=>Navigator.pushNamed(context, "/insights"), child: const Text("Weekly Insights")),
              FilledButton.tonal(onPressed: ()=>Navigator.pushNamed(context, "/settings"), child: const Text("Settings")),
            ],
          )
        ],
      ),
    );
  }
}
