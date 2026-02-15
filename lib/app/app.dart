import 'package:flutter/material.dart';
import '../state/app_state.dart';
import '../ui/screens/home_screen.dart';
import '../ui/screens/meal_screen.dart';
import '../ui/screens/weight_screen.dart';
import '../ui/screens/insights_screen.dart';
import '../ui/screens/settings_screen.dart';

class NutriWalkApp extends StatelessWidget {
  const NutriWalkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AppStateProvider(
      child: MaterialApp(
        title: 'NutriWalk AI',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),
        routes: {
          '/': (_) => const HomeScreen(),
          '/meal': (_) => const MealScreen(),
          '/weight': (_) => const WeightScreen(),
          '/insights': (_) => const InsightsScreen(),
          '/settings': (_) => const SettingsScreen(),
        },
      ),
    );
  }
}
