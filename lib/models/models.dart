enum ActivityLevel { sedentary, light, moderate, active }

class UserProfile {
  final int age;
  final double heightCm;
  final double weightKg;
  final double? goalWeightKg;
  final ActivityLevel activityLevel;
  final String sex; // "male" | "female"

  const UserProfile({
    required this.age,
    required this.heightCm,
    required this.weightKg,
    this.goalWeightKg,
    required this.activityLevel,
    required this.sex,
  });

  Map<String, dynamic> toJson() => {
    'age': age,
    'heightCm': heightCm,
    'weightKg': weightKg,
    'goalWeightKg': goalWeightKg,
    'activityLevel': activityLevel.name,
    'sex': sex,
  };

  static UserProfile fromJson(Map<String, dynamic> j) => UserProfile(
    age: (j['age'] ?? 30) as int,
    heightCm: (j['heightCm'] ?? 170).toDouble(),
    weightKg: (j['weightKg'] ?? 80).toDouble(),
    goalWeightKg: (j['goalWeightKg'] == null) ? null : (j['goalWeightKg']).toDouble(),
    activityLevel: ActivityLevel.values.firstWhere((e) => e.name == (j['activityLevel'] ?? 'light'), orElse: () => ActivityLevel.light),
    sex: (j['sex'] ?? 'male') as String,
  );
}

class MealItem {
  String name;
  double calories;
  double confidence;
  MealItem({required this.name, required this.calories, required this.confidence});

  Map<String, dynamic> toJson() => {'name': name, 'calories': calories, 'confidence': confidence};
  static MealItem fromJson(Map<String, dynamic> j) => MealItem(
    name: (j['name'] ?? 'Unknown') as String,
    calories: (j['calories'] ?? 0).toDouble(),
    confidence: (j['confidence'] ?? 0).toDouble(),
  );
}

class MealLog {
  final String id;
  final String dateISO;
  final List<MealItem> items;
  final double calories;

  MealLog({required this.id, required this.dateISO, required this.items, required this.calories});

  Map<String, dynamic> toJson() => {
    'id': id, 'dateISO': dateISO,
    'items': items.map((e) => e.toJson()).toList(),
    'calories': calories
  };

  static MealLog fromJson(Map<String, dynamic> j) => MealLog(
    id: (j['id'] ?? '') as String,
    dateISO: (j['dateISO'] ?? '') as String,
    items: ((j['items'] ?? []) as List).map((e) => MealItem.fromJson(Map<String,dynamic>.from(e))).toList(),
    calories: (j['calories'] ?? 0).toDouble(),
  );
}

class WeightLog {
  final String dateISO;
  final double weightKg;
  WeightLog({required this.dateISO, required this.weightKg});

  Map<String, dynamic> toJson() => {'dateISO': dateISO, 'weightKg': weightKg};
  static WeightLog fromJson(Map<String, dynamic> j) => WeightLog(
    dateISO: (j['dateISO'] ?? '') as String,
    weightKg: (j['weightKg'] ?? 0).toDouble(),
  );
}

class BehaviorProfile {
  final int avgSteps7d;
  final double complianceRate;
  final double ignoreRate;
  final int dynamicStepTarget;
  final int preferredActiveHour;

  const BehaviorProfile({
    required this.avgSteps7d,
    required this.complianceRate,
    required this.ignoreRate,
    required this.dynamicStepTarget,
    required this.preferredActiveHour,
  });

  Map<String, dynamic> toJson() => {
    'avgSteps7d': avgSteps7d,
    'complianceRate': complianceRate,
    'ignoreRate': ignoreRate,
    'dynamicStepTarget': dynamicStepTarget,
    'preferredActiveHour': preferredActiveHour
  };

  static BehaviorProfile fromJson(Map<String, dynamic> j) => BehaviorProfile(
    avgSteps7d: (j['avgSteps7d'] ?? 0) as int,
    complianceRate: (j['complianceRate'] ?? 0.5).toDouble(),
    ignoreRate: (j['ignoreRate'] ?? 0.0).toDouble(),
    dynamicStepTarget: (j['dynamicStepTarget'] ?? 9000) as int,
    preferredActiveHour: (j['preferredActiveHour'] ?? 18) as int,
  );

  static BehaviorProfile defaults() => const BehaviorProfile(
    avgSteps7d: 0, complianceRate: 0.5, ignoreRate: 0.0, dynamicStepTarget: 9000, preferredActiveHour: 18
  );
}

class NudgeLog {
  final String id;
  final String dateISO;
  final String decision; // sent/suppressed/skipped
  final String userAction; // opened/ignored/unknown
  NudgeLog({required this.id, required this.dateISO, required this.decision, required this.userAction});

  Map<String, dynamic> toJson() => {'id': id, 'dateISO': dateISO, 'decision': decision, 'userAction': userAction};
  static NudgeLog fromJson(Map<String, dynamic> j) => NudgeLog(
    id: (j['id'] ?? '') as String,
    dateISO: (j['dateISO'] ?? '') as String,
    decision: (j['decision'] ?? 'unknown') as String,
    userAction: (j['userAction'] ?? 'unknown') as String,
  );
}
