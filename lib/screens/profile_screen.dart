import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../providers/user_provider.dart';
import '../providers/goal_provider.dart';
import '../providers/stats_provider.dart';
import '../providers/workout_provider.dart';
import '../utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({Key? key}) : super(key: key);

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  // Notification setting flags
  bool _waterReminder = true;
  bool _workoutReminder = true;
  bool _dailyGoalReminder = true;

  @override
  void initState() {
    super.initState();
    _loadNotificationPreferences();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).loadUser();
      Provider.of<GoalProvider>(context, listen: false).loadGoals();
      Provider.of<StatsProvider>(context, listen: false).loadWeeklyStats();
      Provider.of<WorkoutProvider>(context, listen: false).loadWorkouts();
    });
  }

  Future<void> _loadNotificationPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _waterReminder = prefs.getBool('pref_water_reminder') ?? true;
      _workoutReminder = prefs.getBool('pref_workout_reminder') ?? true;
      _dailyGoalReminder = prefs.getBool('pref_goal_reminder') ?? true;
    });
  }

  Future<void> _saveNotificationPreference(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    setState(() {
      if (key == 'pref_water_reminder') _waterReminder = value;
      if (key == 'pref_workout_reminder') _workoutReminder = value;
      if (key == 'pref_goal_reminder') _dailyGoalReminder = value;
    });
    
    // In production, this would register or cancel notifications
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Notification status updated!"),
        duration: const Duration(milliseconds: 600),
      ),
    );
  }

  void _showEditProfileDialog() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    final formKey = GlobalKey<FormState>();
    
    final nameController = TextEditingController(text: userProvider.user.name);
    final ageController = TextEditingController(text: userProvider.user.age.toString());
    final heightController = TextEditingController(text: userProvider.user.height.toString());
    final weightController = TextEditingController(text: userProvider.user.weight.toString());
    String selectedGender = userProvider.user.gender;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text("Edit Profile Info"),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(labelText: "Name"),
                        validator: (v) => v == null || v.isEmpty ? "Name is required" : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: ageController,
                        decoration: const InputDecoration(labelText: "Age"),
                        keyboardType: TextInputType.number,
                        validator: (v) => int.tryParse(v ?? '') == null ? "Enter a valid age" : null,
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<String>(
                        value: selectedGender,
                        decoration: const InputDecoration(labelText: "Gender"),
                        items: ['Male', 'Female', 'Other'].map((g) {
                          return DropdownMenuItem(value: g, child: Text(g));
                        }).toList(),
                        onChanged: (val) {
                          setStateDialog(() {
                            selectedGender = val!;
                          });
                        },
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: heightController,
                        decoration: const InputDecoration(labelText: "Height (cm)"),
                        keyboardType: TextInputType.number,
                        validator: (v) => double.tryParse(v ?? '') == null ? "Enter height" : null,
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: weightController,
                        decoration: const InputDecoration(labelText: "Weight (kg)"),
                        keyboardType: TextInputType.number,
                        validator: (v) => double.tryParse(v ?? '') == null ? "Enter weight" : null,
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  child: const Text("Cancel"),
                  onPressed: () => Navigator.pop(context),
                ),
                TextButton(
                  child: const Text("Save"),
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      userProvider.updateUser(
                        name: nameController.text.trim(),
                        age: int.parse(ageController.text),
                        gender: selectedGender,
                        height: double.parse(heightController.text),
                        weight: double.parse(weightController.text),
                      );
                      Navigator.pop(context);
                    }
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditGoalsDialog() {
    final goalProvider = Provider.of<GoalProvider>(context, listen: false);
    final formKey = GlobalKey<FormState>();
    
    final stepsController = TextEditingController(text: goalProvider.goals.dailySteps.toString());
    final minutesController = TextEditingController(text: goalProvider.goals.weeklyExercise.toString());
    final weightGoalController = TextEditingController(text: goalProvider.goals.weightGoal.toString());

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Update Target Goals"),
          content: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextFormField(
                  controller: stepsController,
                  decoration: const InputDecoration(labelText: "Daily Steps Goal"),
                  keyboardType: TextInputType.number,
                  validator: (v) => int.tryParse(v ?? '') == null ? "Enter steps goal" : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: minutesController,
                  decoration: const InputDecoration(labelText: "Weekly Workout Time (min)"),
                  keyboardType: TextInputType.number,
                  validator: (v) => int.tryParse(v ?? '') == null ? "Enter minutes goal" : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: weightGoalController,
                  decoration: const InputDecoration(labelText: "Target Weight (kg)"),
                  keyboardType: TextInputType.number,
                  validator: (v) => double.tryParse(v ?? '') == null ? "Enter target weight" : null,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              child: const Text("Cancel"),
              onPressed: () => Navigator.pop(context),
            ),
            TextButton(
              child: const Text("Save"),
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  goalProvider.updateGoals(
                    dailySteps: int.parse(stepsController.text),
                    weeklyExercise: int.parse(minutesController.text),
                    weightGoal: double.parse(weightGoalController.text),
                  );
                  Navigator.pop(context);
                }
              },
            ),
          ],
        );
      },
    );
  }

  Color _getBmiColor(String category) {
    switch (category) {
      case 'Underweight':
        return Colors.blue;
      case 'Normal':
        return AppConstants.primaryGreen;
      case 'Overweight':
        return AppConstants.accentOrange;
      case 'Obese':
      default:
        return Colors.red;
    }
  }

  @override
  Widget build(BuildContext buildContext) {
    final userProvider = Provider.of<UserProvider>(buildContext);
    final goalProvider = Provider.of<GoalProvider>(buildContext);
    final workoutProvider = Provider.of<WorkoutProvider>(buildContext);
    
    if (!userProvider.hasUser || !goalProvider.hasGoals) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppConstants.primaryGreen),
        ),
      );
    }

    final isThemeDark = Theme.of(buildContext).brightness == Brightness.dark;
    
    final user = userProvider.user;
    final bmiVal = user.bmi;
    final bmiCat = user.bmiCategory;
    final bmiColor = _getBmiColor(bmiCat);

    // Sum totals of all-time stats for presentation
    final totalWorkoutsLogged = workoutProvider.workouts.length;
    final totalWorkoutCals = workoutProvider.totalCaloriesBurned;
    final totalWorkoutTime = workoutProvider.totalWorkoutDurationMinutes;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My Profile",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: _showEditProfileDialog,
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // User Meta Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isThemeDark ? AppConstants.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isThemeDark ? Colors.white10 : Colors.grey.shade100,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: AppConstants.primaryGreen.withOpacity(0.1),
                    child: const Icon(Icons.person, size: 40, color: AppConstants.primaryGreen),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "${user.gender} • ${user.age} yrs • ${user.height.toInt()} cm • ${user.weight.toInt()} kg",
                          style: TextStyle(
                            fontSize: 13,
                            color: isThemeDark ? AppConstants.darkTextSecondary : AppConstants.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // BMI Calculator Visualizer Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isThemeDark ? AppConstants.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isThemeDark ? Colors.white10 : Colors.grey.shade100,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "BODY MASS INDEX (BMI)",
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0, color: Colors.grey),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: bmiColor.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          bmiCat,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: bmiColor),
                        ),
                      )
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        bmiVal.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(width: 8),
                      const Text("kg/m²", style: TextStyle(fontSize: 14, color: Colors.grey)),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Progress indicator slider showing BMI segments
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (bmiVal / 40.0).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: Colors.grey.shade200,
                      valueColor: AlwaysStoppedAnimation<Color>(bmiColor),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Target Goals Configuration Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isThemeDark ? AppConstants.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isThemeDark ? Colors.white10 : Colors.grey.shade100,
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "TARGET FITNESS GOALS",
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0, color: Colors.grey),
                      ),
                      TextButton.icon(
                        style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
                        icon: const Icon(Icons.edit_note, size: 18, color: AppConstants.primaryGreen),
                        label: const Text("Edit", style: TextStyle(color: AppConstants.primaryGreen)),
                        onPressed: _showEditGoalsDialog,
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildGoalSubitem(Icons.directions_run_rounded, "Daily Steps", "${goalProvider.goals.dailySteps}"),
                      _buildGoalSubitem(Icons.access_time_filled_rounded, "Weekly Cardio", "${goalProvider.goals.weeklyExercise}m"),
                      _buildGoalSubitem(Icons.monitor_weight_rounded, "Target Weight", "${goalProvider.goals.weightGoal}kg"),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // All-Time Totals summary Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isThemeDark ? AppConstants.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isThemeDark ? Colors.white10 : Colors.grey.shade100,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "TOTAL LIFETIME PROGRESS",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          Text("$totalWorkoutsLogged", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const Text("Workouts", style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                      Column(
                        children: [
                          Text("${totalWorkoutTime}m", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const Text("Active Min", style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                      Column(
                        children: [
                          Text("${totalWorkoutCals.toStringAsFixed(0)}", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const Text("Cals (kcal)", style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Local Notifications Toggles
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: isThemeDark ? AppConstants.darkSurface : Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: isThemeDark ? Colors.white10 : Colors.grey.shade100,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "LOCAL REMINDERS & NOTIFICATIONS",
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1.0, color: Colors.grey),
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    activeColor: AppConstants.primaryGreen,
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Hydration Reminder", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: const Text("Daily notification to drink water", style: TextStyle(fontSize: 11)),
                    value: _waterReminder,
                    onChanged: (val) => _saveNotificationPreference('pref_water_reminder', val),
                  ),
                  SwitchListTile(
                    activeColor: AppConstants.primaryGreen,
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Workout Reminder", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: const Text("Daily notification to log custom exercises", style: TextStyle(fontSize: 11)),
                    value: _workoutReminder,
                    onChanged: (val) => _saveNotificationPreference('pref_workout_reminder', val),
                  ),
                  SwitchListTile(
                    activeColor: AppConstants.primaryGreen,
                    contentPadding: EdgeInsets.zero,
                    title: const Text("Daily Goal Milestone", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                    subtitle: const Text("Get notified when you achieve step targets", style: TextStyle(fontSize: 11)),
                    value: _dailyGoalReminder,
                    onChanged: (val) => _saveNotificationPreference('pref_goal_reminder', val),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildGoalSubitem(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: AppConstants.primaryGreen, size: 24),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }
}
