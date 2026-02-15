import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../state/app_state.dart';
import '../../models/models.dart';
import '../../services/meal_api.dart';
import '../../utils/date_utils.dart';
import '../widgets/card_section.dart';

class MealScreen extends StatefulWidget {
  const MealScreen({super.key});

  @override
  State<MealScreen> createState() => _MealScreenState();
}

class _MealScreenState extends State<MealScreen> {
  final _picker = ImagePicker();
  bool _busy = false;
  String? _error;
  List<MealItem> _items = [];
  double _portion = 1.0;

  Future<void> _captureAndAnalyze() async {
    setState(() { _error = null; _busy = true; });
    try {
      final s = AppStateProvider.of(context);
      if (!s.aiLoggingEnabled) {
        setState(() {
          _items = [MealItem(name: "AI logging disabled (manual entry)", calories: 0, confidence: 0)];
          _busy = false;
        });
        return;
      }

      final x = await _picker.pickImage(source: ImageSource.camera, imageQuality: 75);
      if (x == null) { setState(() { _busy = false; }); return; }

      final api = MealApi(s.apiBaseUrl);
      final items = await api.analyzeUpload(File(x.path));
      setState(() { _items = items; _busy = false; });
    } catch (e) {
      setState(() { _error = e.toString(); _items = [MealItem(name:"Manual entry", calories:0, confidence:0)]; _busy = false; });
    }
  }

  double get _totalCalories {
    final base = _items.fold<double>(0, (a,b)=>a+b.calories);
    final p = _portion.clamp(0.5, 2.0);
    return (base * p);
  }

  Future<void> _saveMeal() async {
    final s = AppStateProvider.of(context);
    if (_items.isEmpty) return;

    final meal = MealLog(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      dateISO: isoToday(),
      items: _items,
      calories: _totalCalories,
    );
    await s.addMeal(meal);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Meal saved")));
    setState(() { _items = []; _portion = 1.0; });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("AI Meal Recognition")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          CardSection(
            title: "Capture photo",
            children: [
              FilledButton(
                onPressed: _busy ? null : _captureAndAnalyze,
                child: Text(_busy ? "Analyzing..." : "Take Photo & Analyze"),
              ),
              if (_error != null) ...[
                const SizedBox(height: 10),
                Text(_error!, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 6),
              Text("AI guesses. You correct. Reality stays undefeated.", style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
          CardSection(
            title: "Results (editable)",
            children: [
              if (_items.isEmpty) Text("No items yet.", style: TextStyle(color: Colors.grey.shade700)),
              for (int i=0; i<_items.length; i++) ...[
                TextFormField(
                  initialValue: _items[i].name,
                  decoration: const InputDecoration(labelText: "Food name"),
                  onChanged: (v) => _items[i].name = v,
                ),
                TextFormField(
                  initialValue: _items[i].calories.toStringAsFixed(0),
                  decoration: const InputDecoration(labelText: "Calories"),
                  keyboardType: TextInputType.number,
                  onChanged: (v) => _items[i].calories = double.tryParse(v) ?? 0,
                ),
                Text("Confidence: ${_items[i].confidence.toStringAsFixed(2)}", style: TextStyle(color: Colors.grey.shade700)),
                const Divider(),
              ],
              const SizedBox(height: 6),
              Text("Portion multiplier (0.5x–2x): ${_portion.toStringAsFixed(1)}"),
              Slider(
                value: _portion,
                min: 0.5,
                max: 2.0,
                divisions: 15,
                onChanged: (v) => setState(() { _portion = v; }),
              ),
              Text("Total calories: ${_totalCalories.round()}"),
              const SizedBox(height: 10),
              FilledButton.tonal(
                onPressed: _items.isEmpty ? null : _saveMeal,
                child: const Text("Save meal"),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
