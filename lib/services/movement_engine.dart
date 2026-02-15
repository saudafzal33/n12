import '../models/models.dart';

double _activityMultiplier(ActivityLevel level) {
  switch (level) {
    case ActivityLevel.sedentary: return 1.2;
    case ActivityLevel.light: return 1.375;
    case ActivityLevel.moderate: return 1.55;
    case ActivityLevel.active: return 1.725;
  }
}

double calcBMR(UserProfile p) {
  final w = p.weightKg;
  final h = p.heightCm;
  final a = p.age;
  final s = (p.sex == "female") ? -161 : 5;
  return 10*w + 6.25*h - 5*a + s;
}

double kcalPerKm(double weightKg) => 0.7 * weightKg;

int stepsPerKm(double heightCm) {
  const base = 1450;
  final adjust = ((170 - heightCm) * 3).round();
  final val = base + adjust;
  return val.clamp(1100, 1800);
}

class MovementSuggestion {
  final int bmr;
  final int tdee;
  final int calorieTarget;
  final int surplus;
  final double km;
  final int steps;
  final int minutes;
  MovementSuggestion({
    required this.bmr,
    required this.tdee,
    required this.calorieTarget,
    required this.surplus,
    required this.km,
    required this.steps,
    required this.minutes,
  });
}

MovementSuggestion calorieToMovement(UserProfile p, double caloriesIn) {
  final bmr = calcBMR(p);
  final tdee = bmr * _activityMultiplier(p.activityLevel);
  final target = tdee - 500;
  final surplus = (caloriesIn - target).clamp(0, 999999).toDouble();
  final km = surplus / kcalPerKm(p.weightKg);
  final steps = (km * stepsPerKm(p.heightCm)).round();
  final minutes = (km * 12).round();
  return MovementSuggestion(
    bmr: bmr.round(),
    tdee: tdee.round(),
    calorieTarget: target.round(),
    surplus: surplus.round(),
    km: double.parse(km.toStringAsFixed(2)),
    steps: steps,
    minutes: minutes,
  );
}
