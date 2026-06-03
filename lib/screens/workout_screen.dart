import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/workout_model.dart';
import '../providers/workout_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/workout_card.dart';
import '../utils/constants.dart';

class WorkoutScreen extends StatefulWidget {
  const WorkoutScreen({Key? key}) : super(key: key);

  @override
  State<WorkoutScreen> createState() => _WorkoutScreenState();
}

class _WorkoutScreenState extends State<WorkoutScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<WorkoutProvider>(context, listen: false).loadWorkouts();
    });
  }

  void _showWorkoutForm({WorkoutModel? workout}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _WorkoutFormSheet(workout: workout),
    );
  }

  @override
  Widget build(BuildContext buildContext) {
    final workoutProvider = Provider.of<WorkoutProvider>(buildContext);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Workout Logs",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: workoutProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen))
          : workoutProvider.workouts.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.fitness_center_rounded,
                        size: 64,
                        color: Colors.grey.withOpacity(0.5),
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        "No workouts logged yet",
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "Tap the button below to add your first workout.",
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  itemCount: workoutProvider.workouts.length,
                  itemBuilder: (context, index) {
                    final item = workoutProvider.workouts[index];
                    return WorkoutCard(
                      workout: item,
                      onEdit: () => _showWorkoutForm(workout: item),
                      onDelete: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text("Delete Log"),
                            content: const Text("Are you sure you want to delete this workout log?"),
                            actions: [
                              TextButton(
                                child: const Text("Cancel"),
                                onPressed: () => Navigator.pop(context),
                              ),
                              TextButton(
                                style: TextButton.styleFrom(foregroundColor: Colors.red),
                                child: const Text("Delete"),
                                onPressed: () {
                                  workoutProvider.deleteWorkout(item.id!);
                                  Navigator.pop(context);
                                  ScaffoldMessenger.of(buildContext).showSnackBar(
                                    const SnackBar(content: Text("Workout log deleted")),
                                  );
                                },
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppConstants.primaryGreen,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text("Log Workout"),
        onPressed: () => _showWorkoutForm(),
      ),
    );
  }
}

class _WorkoutFormSheet extends StatefulWidget {
  final WorkoutModel? workout;

  const _WorkoutFormSheet({Key? key, this.workout}) : super(key: key);

  @override
  State<_WorkoutFormSheet> createState() => _WorkoutFormSheetState();
}

class _WorkoutFormSheetState extends State<_WorkoutFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedType;
  late TextEditingController _durationController;
  late TextEditingController _caloriesController;
  late TextEditingController _notesController;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    _selectedType = widget.workout?.exerciseType ?? AppConstants.exerciseTypes.first;
    _durationController = TextEditingController(
      text: widget.workout != null ? widget.workout!.duration.toString() : "",
    );
    _caloriesController = TextEditingController(
      text: widget.workout != null ? widget.workout!.calories.toStringAsFixed(0) : "",
    );
    _notesController = TextEditingController(text: widget.workout?.notes ?? "");
    _selectedDate = widget.workout != null
        ? DateTime.parse(widget.workout!.date.split(' ').first)
        : DateTime.now();
  }

  @override
  void dispose() {
    _durationController.dispose();
    _caloriesController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppConstants.primaryGreen,
              onPrimary: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    final workoutProvider = Provider.of<WorkoutProvider>(context, listen: false);
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    final duration = int.parse(_durationController.text);
    final customCal = _caloriesController.text.isNotEmpty
        ? double.tryParse(_caloriesController.text)
        : null;

    if (widget.workout != null) {
      // Update Mode
      workoutProvider.editWorkout(
        id: widget.workout!.id!,
        exerciseType: _selectedType,
        duration: duration,
        userWeight: userProvider.user.weight,
        customCalories: customCal,
        notes: _notesController.text.trim(),
        date: _selectedDate,
      );
    } else {
      // Add Mode
      workoutProvider.addWorkout(
        exerciseType: _selectedType,
        duration: duration,
        userWeight: userProvider.user.weight,
        customCalories: customCal,
        notes: _notesController.text.trim(),
        date: _selectedDate,
      );
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(widget.workout != null ? "Workout updated successfully" : "Workout logged successfully"),
      ),
    );
  }

  @override
  Widget build(BuildContext buildContext) {
    final isThemeDark = Theme.of(buildContext).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isThemeDark ? AppConstants.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      padding: EdgeInsets.only(
        top: 24,
        left: 24,
        right: 24,
        bottom: MediaQuery.of(buildContext).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sheet Handle Bar
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.workout != null ? "Edit Workout Log" : "Log New Workout",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              const SizedBox(height: 16),

              // Dropdown Selection for Exercise Types
              const Text(
                "EXERCISE TYPE",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: AppConstants.primaryGreen,
                ),
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: _selectedType,
                decoration: InputDecoration(
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                ),
                dropdownColor: isThemeDark ? AppConstants.darkSurface : Colors.white,
                items: AppConstants.exerciseTypes.map((type) {
                  return DropdownMenuItem<String>(
                    value: type,
                    child: Text(type),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedType = val!;
                  });
                },
              ),
              const SizedBox(height: 20),

              // Duration Input
              const Text(
                "DURATION (MINUTES)",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: AppConstants.primaryGreen,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _durationController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  hintText: "e.g., 30",
                  prefixIcon: const Icon(Icons.access_time_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (val) {
                  if (val == null || val.isEmpty) {
                    return "Duration is required";
                  }
                  if (int.tryParse(val) == null || int.parse(val) <= 0) {
                    return "Enter a valid duration";
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Calories Input (Optional)
              const Text(
                "CALORIES BURNED (OPTIONAL)",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: AppConstants.primaryGreen,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _caloriesController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  hintText: "Leave blank to calculate automatically",
                  prefixIcon: const Icon(Icons.local_fire_department_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                validator: (val) {
                  if (val != null && val.isNotEmpty) {
                    if (double.tryParse(val) == null || double.parse(val) < 0) {
                      return "Enter a valid calorie count";
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Notes Input
              const Text(
                "NOTES & REFLECTIONS",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.0,
                  color: AppConstants.primaryGreen,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _notesController,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: "How did it go? (e.g., Felt great!)",
                  prefixIcon: const Icon(Icons.notes_rounded),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Date Selector Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "WORKOUT DATE",
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.0,
                          color: AppConstants.primaryGreen,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "${_selectedDate.year}-${_selectedDate.month.toString().padLeft(2, '0')}-${_selectedDate.day.toString().padLeft(2, '0')}",
                        style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  TextButton.icon(
                    onPressed: _pickDate,
                    icon: const Icon(Icons.calendar_month_rounded, color: AppConstants.primaryGreen),
                    label: const Text(
                      "Change Date",
                      style: TextStyle(color: AppConstants.primaryGreen, fontWeight: FontWeight.bold),
                    ),
                  )
                ],
              ),
              const SizedBox(height: 28),

              // Save Action Button
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppConstants.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 2,
                  ),
                  onPressed: _submitForm,
                  child: Text(
                    widget.workout != null ? "Save Changes" : "Log Workout",
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
