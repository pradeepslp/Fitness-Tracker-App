import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/stats_provider.dart';
import '../providers/user_provider.dart';
import '../utils/constants.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({Key? key}) : super(key: key);

  String _formatDuration(int totalSeconds) {
    final int hours = totalSeconds ~/ 3600;
    final int minutes = (totalSeconds % 3600) ~/ 60;
    final int seconds = totalSeconds % 60;

    final String hStr = hours.toString().padLeft(2, '0');
    final String mStr = minutes.toString().padLeft(2, '0');
    final String sStr = seconds.toString().padLeft(2, '0');

    return "$hStr:$mStr:$sStr";
  }

  @override
  Widget build(BuildContext buildContext) {
    final statsProvider = Provider.of<StatsProvider>(buildContext);
    final userProvider = Provider.of<UserProvider>(buildContext);
    final isThemeDark = Theme.of(buildContext).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "GPS Track Activity",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Track Status Banner
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: statsProvider.isTrackingGPS
                    ? AppConstants.primaryGreen.withOpacity(0.1)
                    : Colors.grey.withOpacity(0.05),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: statsProvider.isTrackingGPS
                      ? AppConstants.primaryGreen.withOpacity(0.2)
                      : Colors.transparent,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    statsProvider.isTrackingGPS
                        ? Icons.gps_fixed_rounded
                        : Icons.gps_off_rounded,
                    color: statsProvider.isTrackingGPS
                        ? AppConstants.primaryGreen
                        : Colors.grey,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          statsProvider.isTrackingGPS
                              ? "GPS Tracking Session Active"
                              : "GPS Tracking Inactive",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: statsProvider.isTrackingGPS
                                ? AppConstants.primaryGreen
                                : (isThemeDark ? Colors.white : Colors.black),
                          ),
                        ),
                        Text(
                          statsProvider.isTrackingGPS
                              ? "Calculating real-time route speed and calories..."
                              : "Tap Start Workout below to count walk/run metrics.",
                          style: TextStyle(
                            fontSize: 11,
                            color: isThemeDark
                                ? AppConstants.darkTextSecondary
                                : AppConstants.lightTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // Big Timer Visual
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Circular Outer Ring
                  Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isThemeDark
                          ? AppConstants.darkSurface
                          : Colors.white,
                      border: Border.all(
                        color: statsProvider.isTrackingGPS
                            ? AppConstants.primaryGreen.withOpacity(0.4)
                            : Colors.grey.shade200,
                        width: 12,
                      ),
                      boxShadow: [
                        if (!isThemeDark)
                          BoxShadow(
                            color: Colors.grey.shade100,
                            blurRadius: 16,
                            offset: const Offset(0, 8),
                          )
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          statsProvider.isTrackingGPS ? "DURATION" : "READY",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: isThemeDark
                                ? AppConstants.darkTextSecondary
                                : AppConstants.lightTextSecondary,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _formatDuration(statsProvider.sessionSeconds),
                          style: const TextStyle(
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            letterSpacing: -1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${statsProvider.currentSpeed.toStringAsFixed(1)} km/h",
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: AppConstants.secondaryBlue,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 40),

                  // Session Details
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Column(
                        children: [
                          const Icon(
                            Icons.directions_run_rounded,
                            color: AppConstants.primaryGreen,
                            size: 28,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Today's Steps",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            "${statsProvider.steps}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Icon(
                            Icons.map_rounded,
                            color: AppConstants.secondaryBlue,
                            size: 28,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Distance",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            "${statsProvider.distance.toStringAsFixed(2)} km",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        children: [
                          const Icon(
                            Icons.local_fire_department_rounded,
                            color: AppConstants.accentOrange,
                            size: 28,
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            "Calories",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          Text(
                            "${statsProvider.calories.toStringAsFixed(1)} kcal",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Start/Stop Control Button
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: statsProvider.isTrackingGPS
                        ? Colors.redAccent
                        : AppConstants.primaryGreen,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 4,
                  ),
                  onPressed: () {
                    if (statsProvider.isTrackingGPS) {
                      statsProvider.stopGPSTracking();
                      ScaffoldMessenger.of(buildContext).showSnackBar(
                        const SnackBar(
                          content: Text("GPS tracking session stopped. Data saved locally."),
                        ),
                      );
                    } else {
                      statsProvider.startGPSTracking(userProvider.user.weight);
                      ScaffoldMessenger.of(buildContext).showSnackBar(
                        const SnackBar(
                          content: Text("GPS tracking session started successfully."),
                        ),
                      );
                    }
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        statsProvider.isTrackingGPS
                            ? Icons.stop_rounded
                            : Icons.play_arrow_rounded,
                        size: 28,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        statsProvider.isTrackingGPS
                            ? "Stop Tracking Session"
                            : "Start GPS Workout",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
