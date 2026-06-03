import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/user_provider.dart';
import '../providers/goal_provider.dart';
import '../main.dart';
import '../utils/constants.dart';

class SetupScreen extends StatefulWidget {
  const SetupScreen({Key? key}) : super(key: key);

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  final _formKey = GlobalKey<FormState>();

  // Text controllers
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  final _stepsGoalController = TextEditingController(text: "10000");
  final _exerciseGoalController = TextEditingController(text: "150");
  final _weightGoalController = TextEditingController();
  
  String _selectedGender = 'Male';

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _stepsGoalController.dispose();
    _exerciseGoalController.dispose();
    _weightGoalController.dispose();
    super.dispose();
  }

  Future<void> _submitSetup() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);

    final name = _nameController.text.trim();
    final age = int.parse(_ageController.text);
    final height = double.parse(_heightController.text);
    final weight = double.parse(_weightController.text);

    final stepsGoal = int.parse(_stepsGoalController.text);
    final exerciseGoal = int.parse(_exerciseGoalController.text);
    final weightGoal = double.parse(_weightGoalController.text);

    // 1. Save user profile info to SQLite
    await userProvider.updateUser(
      name: name,
      age: age,
      gender: _selectedGender,
      height: height,
      weight: weight,
    );

    // 2. Save goals info to SQLite
    await goalProvider.updateGoals(
      dailySteps: stepsGoal,
      weeklyExercise: exerciseGoal,
      weightGoal: weightGoal,
    );

    // 3. Mark setup complete in SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('has_completed_setup', true);

    // 4. Redirect to Main Navigation Container
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const MainNavigationContainer()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isThemeDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "FitTrack Setup",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "Welcome to FitTrack!",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  "Configure your profile metrics and daily targets. No default values are set. This onboarding step is required only once.",
                  style: TextStyle(
                    fontSize: 14,
                    color: isThemeDark
                        ? AppConstants.darkTextSecondary
                        : AppConstants.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),

                // SECTION 1: Personal Profile
                const Text(
                  "1. PERSONAL PROFILE Details",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: AppConstants.primaryGreen,
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: "Full Name",
                    prefixIcon: const Icon(Icons.person_rounded),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) => v == null || v.trim().isEmpty ? "Name is required" : null,
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _ageController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Age (yrs)",
                          prefixIcon: const Icon(Icons.calendar_today_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return "Required";
                          final parsed = int.tryParse(v);
                          if (parsed == null || parsed <= 0 || parsed > 120) return "Invalid age";
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedGender,
                        decoration: InputDecoration(
                          labelText: "Gender",
                          prefixIcon: const Icon(Icons.wc_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        dropdownColor: isThemeDark ? AppConstants.darkSurface : Colors.white,
                        items: ['Male', 'Female', 'Other'].map((g) {
                          return DropdownMenuItem(value: g, child: Text(g));
                        }).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedGender = val!;
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _heightController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Height (cm)",
                          prefixIcon: const Icon(Icons.height_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return "Required";
                          final parsed = double.tryParse(v);
                          if (parsed == null || parsed < 50 || parsed > 250) return "Invalid height";
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _weightController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Weight (kg)",
                          prefixIcon: const Icon(Icons.monitor_weight_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return "Required";
                          final parsed = double.tryParse(v);
                          if (parsed == null || parsed < 10 || parsed > 300) return "Invalid weight";
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                // SECTION 2: Goals
                const Text(
                  "2. FITNESS TARGET GOALS",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.0,
                    color: AppConstants.primaryGreen,
                  ),
                ),
                const SizedBox(height: 16),

                TextFormField(
                  controller: _stepsGoalController,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: "Daily Steps Target",
                    prefixIcon: const Icon(Icons.directions_run_rounded),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) return "Steps goal is required";
                    final parsed = int.tryParse(v);
                    if (parsed == null || parsed < 100) return "Must be at least 100 steps";
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _exerciseGoalController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Cardio Goal (min/wk)",
                          prefixIcon: const Icon(Icons.access_time_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return "Cardio goal required";
                          final parsed = int.tryParse(v);
                          if (parsed == null || parsed <= 0) return "Invalid duration";
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _weightGoalController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: "Goal Weight (kg)",
                          prefixIcon: const Icon(Icons.flag_rounded),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        validator: (v) {
                          if (v == null || v.isEmpty) return "Target weight required";
                          final parsed = double.tryParse(v);
                          if (parsed == null || parsed < 10 || parsed > 300) return "Invalid weight target";
                          return null;
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 40),

                // Get Started Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppConstants.primaryGreen,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                      elevation: 2,
                    ),
                    onPressed: _submitSetup,
                    child: const Text(
                      "Save Profile & Get Started",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
