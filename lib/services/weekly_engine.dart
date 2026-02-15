class WeeklyGate {
  final int weeklyDeficit;
  final bool sufficient;
  final String advisory;
  WeeklyGate({required this.weeklyDeficit, required this.sufficient, required this.advisory});
}

WeeklyGate weeklyDeficitGate(int weeklyTargetSum, int weeklyCaloriesIn) {
  final deficit = weeklyTargetSum - weeklyCaloriesIn;
  final ok = deficit >= 500;
  return WeeklyGate(
    weeklyDeficit: deficit,
    sufficient: ok,
    advisory: ok ? "Weekly deficit looks fine. No aggressive daily compensation." : "Weekly deficit is low. Gentle extra movement may help.",
  );
}
