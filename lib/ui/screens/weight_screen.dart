import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../models/models.dart';
import '../../utils/date_utils.dart';
import '../widgets/card_section.dart';

class WeightScreen extends StatefulWidget {
  const WeightScreen({super.key});

  @override
  State<WeightScreen> createState() => _WeightScreenState();
}

class _WeightScreenState extends State<WeightScreen> {
  final _controller = TextEditingController();

  bool _plateau(List<WeightLog> w) {
    if (w.length < 14) return false;
    final last14 = w.sublist(w.length - 14);
    final first = last14.first.weightKg;
    final last = last14.last.weightKg;
    return (first - last) < 0.3;
  }

  double _movingAvg(List<WeightLog> w, int idx) {
    final start = (idx - 6).clamp(0, idx);
    final slice = w.sublist(start, idx+1);
    final avg = slice.fold<double>(0, (a,b)=>a+b.weightKg) / slice.length;
    return avg;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStateProvider.of(context);
    final weights = [...s.weights]..sort((a,b)=>a.dateISO.compareTo(b.dateISO));
    final plateau = _plateau(weights);

    return Scaffold(
      appBar: AppBar(title: const Text("Daily Weight")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          CardSection(
            title: "Log today’s weight",
            children: [
              TextField(
                controller: _controller,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: "e.g., 78.5"),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () async {
                  final v = double.tryParse(_controller.text.trim());
                  if (v == null || v < 20 || v > 300) return;
                  await s.upsertWeight(WeightLog(dateISO: isoToday(), weightKg: v));
                  _controller.clear();
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Weight saved")));
                },
                child: const Text("Save weight"),
              ),
              if (plateau) ...[
                const SizedBox(height: 10),
                const Text("Plateau detected (14 days). Consider small routine changes.", style: TextStyle(color: Colors.red)),
              ]
            ],
          ),
          CardSection(
            title: "Recent logs (moving average)",
            children: [
              if (weights.isEmpty) Text("No weights yet.", style: TextStyle(color: Colors.grey.shade700)),
              for (int i = (weights.length - 14).clamp(0, weights.length); i < weights.length; i++) ...[
                Text("${weights[i].dateISO}: ${weights[i].weightKg.toStringAsFixed(1)} kg (7d avg: ${_movingAvg(weights, i).toStringAsFixed(1)})"),
              ]
            ],
          )
        ],
      ),
    );
  }
}
