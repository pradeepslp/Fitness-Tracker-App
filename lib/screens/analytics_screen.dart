import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stats_provider.dart';
import '../providers/workout_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/chart_widget.dart';
import '../utils/constants.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({Key? key}) : super(key: key);

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  String _selectedMetric = 'Steps'; // 'Steps', 'Calories', 'Distance', 'Workouts'

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<StatsProvider>(context, listen: false).loadWeeklyStats();
      Provider.of<WorkoutProvider>(context, listen: false).loadWorkouts();
    });
  }

  List<double> _getWeeklyValues(StatsProvider statsProvider, WorkoutProvider workoutProvider) {
    switch (_selectedMetric) {
      case 'Calories':
        return statsProvider.weeklyStats.map((s) => s.calories).toList();
      case 'Distance':
        return statsProvider.weeklyStats.map((s) => s.distance).toList();
      case 'Workouts':
        // Map daily workouts based on dates in weekly stats
        return statsProvider.weeklyStats.map((s) {
          final date = s.date;
          return workoutProvider.workouts
              .where((w) => w.date.startsWith(date))
              .fold(0.0, (sum, w) => sum + w.duration.toDouble());
        }).toList();
      case 'Steps':
      default:
        return statsProvider.weeklyStats.map((s) => s.steps.toDouble()).toList();
    }
  }

  String _getMetricUnit() {
    switch (_selectedMetric) {
      case 'Calories':
        return 'kcal';
      case 'Distance':
        return 'km';
      case 'Workouts':
        return 'min';
      case 'Steps':
      default:
        return 'steps';
    }
  }

  Color _getMetricColor() {
    switch (_selectedMetric) {
      case 'Calories':
        return AppConstants.accentOrange;
      case 'Distance':
        return AppConstants.secondaryBlue;
      case 'Workouts':
        return Colors.deepPurpleAccent;
      case 'Steps':
      default:
        return AppConstants.primaryGreen;
    }
  }

  @override
  Widget build(BuildContext buildContext) {
    final statsProvider = Provider.of<StatsProvider>(buildContext);
    final workoutProvider = Provider.of<WorkoutProvider>(buildContext);
    final userProvider = Provider.of<UserProvider>(buildContext);
    final isThemeDark = Theme.of(buildContext).brightness == Brightness.dark;

    final weeklyValues = _getWeeklyValues(statsProvider, workoutProvider);
    final total = weeklyValues.fold(0.0, (sum, val) => sum + val);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Weekly Insights",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: statsProvider.isLoading
          ? const Center(child: CircularProgressIndicator(color: AppConstants.primaryGreen))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Metric Selector Chips
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: ['Steps', 'Calories', 'Distance', 'Workouts'].map((metric) {
                      final isSelected = _selectedMetric == metric;
                      Color chipColor = AppConstants.primaryGreen;
                      if (metric == 'Calories') chipColor = AppConstants.accentOrange;
                      if (metric == 'Distance') chipColor = AppConstants.secondaryBlue;
                      if (metric == 'Workouts') chipColor = Colors.deepPurpleAccent;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedMetric = metric),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: isSelected
                                ? chipColor
                                : (isThemeDark ? AppConstants.darkSurface : Colors.white),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected
                                  ? chipColor
                                  : (isThemeDark ? Colors.white12 : Colors.grey.shade200),
                            ),
                          ),
                          child: Text(
                            metric,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : (isThemeDark ? Colors.grey : Colors.grey.shade600),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),

                  // The Chart Container
                  WeeklyChartWidget(
                    title: "$_selectedMetric Progress",
                    values: weeklyValues,
                    unit: _getMetricUnit(),
                    primaryColor: _getMetricColor(),
                  ),
                  const SizedBox(height: 24),

                  // Achievement & Summary Section
                  const Text(
                    "ANALYTICS SUMMARY",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      color: AppConstants.primaryGreen,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Weekly aggregate card
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: isThemeDark ? AppConstants.darkSurface : Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: isThemeDark ? Colors.white10 : Colors.grey.shade100,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Weekly Average",
                              style: TextStyle(
                                fontSize: 14,
                                color: isThemeDark
                                    ? AppConstants.darkTextSecondary
                                    : AppConstants.lightTextSecondary,
                              ),
                            ),
                            Text(
                              "${(total / 7.0).toStringAsFixed(_selectedMetric == 'Steps' || _selectedMetric == 'Workouts' ? 0 : 1)} ${_getMetricUnit()}/day",
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              "Weekly Total",
                              style: TextStyle(
                                fontSize: 14,
                                color: isThemeDark
                                    ? AppConstants.darkTextSecondary
                                    : AppConstants.lightTextSecondary,
                              ),
                            ),
                            Text(
                              "${total.toStringAsFixed(_selectedMetric == 'Steps' || _selectedMetric == 'Workouts' ? 0 : 1)} ${_getMetricUnit()}",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: _getMetricColor(),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Dummy Seeder Helper for demonstration (if charts are empty)
                  if (statsProvider.weeklyStats.every((s) => s.steps == 0)) ...[
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppConstants.primaryGreen.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppConstants.primaryGreen.withOpacity(0.3)),
                      ),
                      child: Column(
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.info_outline, color: AppConstants.primaryGreen),
                              SizedBox(width: 8),
                              Text(
                                "No history data found",
                                style: TextStyle(fontWeight: FontWeight.bold, color: AppConstants.primaryGreen),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "To inspect the charts in different configurations immediately, seed mock history details to fill the graphs.",
                            style: TextStyle(fontSize: 12),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppConstants.primaryGreen,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () async {
                                await statsProvider.seedDummyHistoryData(userProvider.user.weight);
                                ScaffoldMessenger.of(buildContext).showSnackBar(
                                  const SnackBar(content: Text("Mock weekly statistics seeded!")),
                                );
                              },
                              child: const Text("Seed Demo Graph Data"),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}
