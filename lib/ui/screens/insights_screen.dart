import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../utils/date_utils.dart';
import '../../services/movement_engine.dart';
import '../../services/weekly_engine.dart';
import '../widgets/card_section.dart';

class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = AppStateProvider.of(context);
    final movementBase = calorieToMovement(s.profile, 0);
    final weekStart = weekStartISO();
    final weeklyTargetSum = movementBase.calorieTarget * 7;
    final weeklyCalories = s.meals.where((m) => m.dateISO.compareTo(weekStart) >= 0).fold<int>(0, (a,b)=>a+b.calories.round());
    final weekly = weeklyDeficitGate(weeklyTargetSum, weeklyCalories);

    return Scaffold(
      appBar: AppBar(title: const Text("Weekly Insights")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          CardSection(
            title: "Weekly deficit (intelligence layer)",
            children: [
              Text("Week start: $weekStart"),
              Text("Weekly target calories: $weeklyTargetSum"),
              Text("Calories eaten this week: $weeklyCalories"),
              Text("Weekly deficit: ${weekly.weeklyDeficit} kcal", style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(weekly.advisory, style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
          CardSection(
            title: "Adaptive target",
            children: [
              Text("Dynamic step target: ${s.behavior.dynamicStepTarget}", style: const TextStyle(fontWeight: FontWeight.w700)),
              Text("If you comply often, target increases (max 12k). If not, it eases off (min 8k).", style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
        ],
      ),
    );
  }
}
