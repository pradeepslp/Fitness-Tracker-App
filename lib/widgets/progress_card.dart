import 'package:flutter/material.dart';
import '../utils/constants.dart';

class ProgressCard extends StatelessWidget {
  final int currentSteps;
  final int dailyGoal;
  final double progress;

  const ProgressCard({
    Key? key,
    required this.currentSteps,
    required this.dailyGoal,
    required this.progress,
  }) : super(key: key);

  @override
  Widget build(BuildContext buildContext) {
    final remainingSteps = dailyGoal - currentSteps;
    final isThemeDark = Theme.of(buildContext).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: isThemeDark ? AppConstants.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          if (!isThemeDark)
            BoxShadow(
              color: Colors.grey.shade100,
              blurRadius: 16,
              offset: const Offset(0, 8),
            )
        ],
        border: Border.all(
          color: isThemeDark
              ? Colors.white.withOpacity(0.05)
              : Colors.grey.shade100,
        ),
      ),
      child: Column(
        children: [
          const Text(
            "TODAY'S STEP COUNT",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 13,
              letterSpacing: 1.2,
              color: AppConstants.primaryGreen,
            ),
          ),
          const SizedBox(height: 24),
          Stack(
            alignment: Alignment.center,
            children: [
              // Outer Circle Shadow
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: 1.0,
                  strokeWidth: 16,
                  color: isThemeDark
                      ? Colors.white.withOpacity(0.05)
                      : Colors.grey.shade100,
                ),
              ),
              // Main Progress Circle
              SizedBox(
                width: 200,
                height: 200,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 16,
                  strokeCap: StrokeCap.round,
                  color: AppConstants.primaryGreen,
                  backgroundColor: Colors.transparent,
                ),
              ),
              // Inner Text Content
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.directions_run_rounded,
                    size: 32,
                    color: AppConstants.primaryGreen,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    currentSteps.toString(),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Goal: $dailyGoal",
                    style: TextStyle(
                      fontSize: 13,
                      color: isThemeDark
                          ? AppConstants.darkTextSecondary
                          : AppConstants.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text(
                    remainingSteps > 0 ? remainingSteps.toString() : "0",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Remaining",
                    style: TextStyle(
                      fontSize: 12,
                      color: isThemeDark
                          ? AppConstants.darkTextSecondary
                          : AppConstants.lightTextSecondary,
                    ),
                  ),
                ],
              ),
              Container(
                height: 24,
                width: 1,
                color: isThemeDark
                    ? Colors.white.withOpacity(0.1)
                    : Colors.grey.shade200,
              ),
              Column(
                children: [
                  Text(
                    "${(progress * 100).toInt()}%",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    "Completed",
                    style: TextStyle(
                      fontSize: 12,
                      color: isThemeDark
                          ? AppConstants.darkTextSecondary
                          : AppConstants.lightTextSecondary,
                    ),
                  ),
                ],
              ),
            ],
          )
        ],
      ),
    );
  }
}
