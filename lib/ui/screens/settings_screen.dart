import 'package:flutter/material.dart';
import '../../state/app_state.dart';
import '../../models/models.dart';
import '../widgets/card_section.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _api = TextEditingController();
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  ActivityLevel _level = ActivityLevel.light;
  String _sex = "male";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final s = AppStateProvider.of(context);
    _api.text = s.apiBaseUrl;
    _age.text = s.profile.age.toString();
    _height.text = s.profile.heightCm.toStringAsFixed(0);
    _weight.text = s.profile.weightKg.toStringAsFixed(1);
    _level = s.profile.activityLevel;
    _sex = s.profile.sex;
  }

  @override
  Widget build(BuildContext context) {
    final s = AppStateProvider.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Settings")),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          CardSection(
            title: "Backend",
            children: [
              TextField(
                controller: _api,
                decoration: const InputDecoration(labelText: "API base URL"),
              ),
              const SizedBox(height: 10),
              FilledButton.tonal(
                onPressed: () async {
                  await s.setApiBaseUrl(_api.text.trim());
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("API URL saved")));
                },
                child: const Text("Save API URL"),
              ),
              Text("Example emulator: http://10.0.2.2:4000", style: TextStyle(color: Colors.grey.shade700)),
            ],
          ),
          CardSection(
            title: "Privacy",
            children: [
              SwitchListTile(
                value: s.aiLoggingEnabled,
                title: const Text("Enable AI meal logging"),
                onChanged: (v) async => s.setAiLogging(v),
              ),
            ],
          ),
          CardSection(
            title: "User profile",
            children: [
              TextField(controller: _age, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Age")),
              TextField(controller: _height, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Height (cm)")),
              TextField(controller: _weight, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: "Weight (kg)")),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ActivityLevel.values.map((lvl) => ChoiceChip(
                  label: Text(lvl.name),
                  selected: _level == lvl,
                  onSelected: (_) => setState(() { _level = lvl; }),
                )).toList(),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ["male","female"].map((x) => ChoiceChip(
                  label: Text(x),
                  selected: _sex == x,
                  onSelected: (_) => setState(() { _sex = x; }),
                )).toList(),
              ),
              const SizedBox(height: 10),
              FilledButton(
                onPressed: () async {
                  final age = int.tryParse(_age.text.trim()) ?? s.profile.age;
                  final h = double.tryParse(_height.text.trim()) ?? s.profile.heightCm;
                  final w = double.tryParse(_weight.text.trim()) ?? s.profile.weightKg;
                  await s.setProfile(UserProfile(
                    age: age,
                    heightCm: h,
                    weightKg: w,
                    goalWeightKg: s.profile.goalWeightKg,
                    activityLevel: _level,
                    sex: _sex,
                  ));
                  if (!mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Profile saved")));
                },
                child: const Text("Save profile"),
              )
            ],
          ),
          CardSection(
            title: "Danger zone",
            children: [
              FilledButton.tonal(
                onPressed: () async {
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text("Delete all local data?"),
                      content: const Text("This removes meals, weights, and learning data."),
                      actions: [
                        TextButton(onPressed: ()=>Navigator.pop(context,false), child: const Text("Cancel")),
                        TextButton(onPressed: ()=>Navigator.pop(context,true), child: const Text("Delete")),
                      ],
                    ),
                  );
                  if (ok == true) await s.resetAll();
                },
                child: const Text("Delete all local data"),
              ),
              Text("Sometimes the best habit is deleting the app. But you asked for AI.", style: TextStyle(color: Colors.grey.shade700)),
            ],
          )
        ],
      ),
    );
  }
}
