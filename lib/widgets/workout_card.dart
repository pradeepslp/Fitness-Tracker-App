import 'package:flutter/material.dart';
import '../models/workout_model.dart';
import '../utils/constants.dart';

class WorkoutCard extends StatelessWidget {
  final WorkoutModel workout;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const WorkoutCard({
    Key? key,
    required this.workout,
    required this.onDelete,
    required this.onEdit,
  }) : super(key: key);

  IconData _getIconForType(String type) {
    switch (type.toLowerCase()) {
      case 'walking':
        return Icons.directions_walk_rounded;
      case 'running':
        return Icons.directions_run_rounded;
      case 'cycling':
        return Icons.directions_bike_rounded;
      case 'yoga':
        return Icons.self_improvement_rounded;
      case 'gym':
        return Icons.fitness_center_rounded;
      case 'swimming':
        return Icons.pool_rounded;
      case 'football':
        return Icons.sports_soccer_rounded;
      case 'basketball':
        return Icons.sports_basketball_rounded;
      default:
        return Icons.flash_on_rounded;
    }
  }

  Color _getColorForType(String type) {
    switch (type.toLowerCase()) {
      case 'walking':
        return Colors.green;
      case 'running':
        return Colors.orange;
      case 'cycling':
        return Colors.blue;
      case 'yoga':
        return Colors.purple;
      case 'gym':
        return Colors.red;
      case 'swimming':
        return Colors.cyan;
      case 'football':
        return Colors.lightGreen;
      case 'basketball':
        return Colors.deepOrange;
      default:
        return AppConstants.primaryGreen;
    }
  }

  @override
  Widget build(BuildContext buildContext) {
    final isThemeDark = Theme.of(buildContext).brightness == Brightness.dark;
    final color = _getColorForType(workout.exerciseType);

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            // Exercise Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(
                _getIconForType(workout.exerciseType),
                color: color,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            // Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    workout.exerciseType,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_rounded,
                        size: 14,
                        color: isThemeDark
                            ? AppConstants.darkTextSecondary
                            : AppConstants.lightTextSecondary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${workout.duration} min",
                        style: TextStyle(
                          fontSize: 13,
                          color: isThemeDark
                              ? AppConstants.darkTextSecondary
                              : AppConstants.lightTextSecondary,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(
                        Icons.local_fire_department_rounded,
                        size: 14,
                        color: AppConstants.accentOrange,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        "${workout.calories.toStringAsFixed(1)} kcal",
                        style: TextStyle(
                          fontSize: 13,
                          color: isThemeDark
                              ? AppConstants.darkTextSecondary
                              : AppConstants.lightTextSecondary,
                        ),
                      ),
                    ],
                  ),
                  if (workout.notes.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      workout.notes,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: isThemeDark
                            ? AppConstants.darkTextSecondary.withOpacity(0.7)
                            : AppConstants.lightTextSecondary.withOpacity(0.7),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            // Edit / Delete Actions
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  onPressed: onEdit,
                  color: isThemeDark
                      ? AppConstants.darkTextSecondary
                      : AppConstants.lightTextSecondary,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded, size: 20),
                  onPressed: onDelete,
                  color: Colors.red.shade400,
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
