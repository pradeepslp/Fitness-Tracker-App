import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stats_provider.dart';
import '../providers/goal_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/progress_card.dart';
import '../widgets/stat_card.dart';
import '../utils/constants.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final statsProvider = Provider.of<StatsProvider>(context, listen: false);
      final goalProvider = Provider.of<GoalProvider>(context, listen: false);

      await userProvider.loadUser();
      final weight = userProvider.user.weight;
      await statsProvider.loadTodayStats(weight);
      await statsProvider.initStepTracking(weight);
      await goalProvider.loadGoals();
    });
  }

  @override
  Widget build(BuildContext buildContext) {
    final statsProvider = Provider.of<StatsProvider>(buildContext);
    final goalProvider = Provider.of<GoalProvider>(buildContext);
    final userProvider = Provider.of<UserProvider>(buildContext);

    if (!userProvider.hasUser || !goalProvider.hasGoals) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(color: AppConstants.primaryGreen),
        ),
      );
    }

    final currentSteps = statsProvider.steps;
    final dailyGoal = goalProvider.goals.dailySteps;
    final progress = goalProvider.getStepsProgress(currentSteps);

    final isThemeDark = Theme.of(buildContext).brightness == Brightness.dark;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Welcome back,",
                        style: TextStyle(
                          fontSize: 14,
                          color: isThemeDark
                              ? AppConstants.darkTextSecondary
                              : AppConstants.lightTextSecondary,
                        ),
                      ),
                      Text(
                        userProvider.user.name,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  // Small Profile Avatar Icon
                  CircleAvatar(
                    radius: 22,
                    backgroundColor: AppConstants.primaryGreen.withOpacity(0.1),
                    child: const Icon(
                      Icons.person_rounded,
                      color: AppConstants.primaryGreen,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Main Steps Progress Card
              ProgressCard(
                currentSteps: currentSteps,
                dailyGoal: dailyGoal,
                progress: progress,
              ),
              const SizedBox(height: 20),

              // Stats Subheader
              const Text(
                "TODAY'S METRICS",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: AppConstants.primaryGreen,
                ),
              ),
              const SizedBox(height: 12),

              // Grid of other stats
              GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.1,
                children: [
                  StatCard(
                    title: "CALORIES",
                    value: statsProvider.calories.toStringAsFixed(1),
                    unit: "kcal",
                    icon: Icons.local_fire_department_rounded,
                    iconColor: AppConstants.accentOrange,
                    progressColor: AppConstants.accentOrange,
                    progress: statsProvider.calories / 500, // standard active calorie bar (500 kcal baseline)
                  ),
                  StatCard(
                    title: "DISTANCE",
                    value: statsProvider.distance.toStringAsFixed(2),
                    unit: "km",
                    icon: Icons.map_rounded,
                    iconColor: AppConstants.secondaryBlue,
                    progressColor: AppConstants.secondaryBlue,
                    progress: statsProvider.distance / 5.0, // 5km daily target progress bar
                  ),
                  StatCard(
                    title: "ACTIVE TIME",
                    value: statsProvider.activeTime.toString(),
                    unit: "min",
                    icon: Icons.timer_rounded,
                    iconColor: Colors.deepPurpleAccent,
                    progressColor: Colors.deepPurpleAccent,
                    progress: statsProvider.activeTime / 30, // 30 mins standard daily active goal
                  ),
                  StatCard(
                    title: "SPEED",
                    value: statsProvider.currentSpeed.toStringAsFixed(1),
                    unit: "km/h",
                    icon: Icons.speed_rounded,
                    iconColor: Colors.teal,
                    progressColor: Colors.teal,
                    progress: statsProvider.currentSpeed / 10.0,
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Sensor Status Info Bar
              const Text(
                "HARDWARE SENSORS STATUS",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                  color: AppConstants.primaryGreen,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: _buildSensorStatusChip(
                      context,
                      icon: Icons.directions_walk_rounded,
                      label: "Step Counter",
                      isActive: statsProvider.isPedometerAvailable,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildSensorStatusChip(
                      context,
                      icon: Icons.location_on_rounded,
                      label: "GPS Tracking",
                      isActive: statsProvider.isGPSAvailable,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (!statsProvider.isPedometerAvailable && statsProvider.isGPSAvailable)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppConstants.secondaryBlue.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppConstants.secondaryBlue.withOpacity(0.2)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.info_outline, color: AppConstants.secondaryBlue, size: 18),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          "Pedometer not found. Automatically tracking steps using GPS coordinate changes.",
                          style: TextStyle(
                            fontSize: 11,
                            color: isThemeDark
                                ? AppConstants.darkTextSecondary
                                : AppConstants.lightTextSecondary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSensorStatusChip(
    BuildContext context, {
    required IconData icon,
    required String label,
    required bool isActive,
  }) {
    final isThemeDark = Theme.of(context).brightness == Brightness.dark;
    final activeColor = AppConstants.primaryGreen;
    const inactiveColor = Colors.grey;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isThemeDark ? AppConstants.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isActive
              ? activeColor.withOpacity(0.2)
              : inactiveColor.withOpacity(0.2),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 18,
            color: isActive ? activeColor : inactiveColor,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isActive
                  ? (isThemeDark ? Colors.white : Colors.black)
                  : inactiveColor,
            ),
          ),
          const SizedBox(width: 8),
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isActive ? activeColor : Colors.redAccent,
            ),
          )
        ],
      ),
    );
  }
}
