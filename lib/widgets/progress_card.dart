import 'package:flutter/material.dart';
import '../models/fitness_log.dart';

class ProgressCard extends StatelessWidget {
  final String type;
  final double current;
  final double goal;
  final VoidCallback onTap;

  const ProgressCard({
    super.key,
    required this.type,
    required this.current,
    required this.goal,
    required this.onTap,
  });

  String _getTitle() {
    switch (type) {
      case FitnessLog.typeSteps:
        return 'Steps';
      case FitnessLog.typeWorkout:
        return 'Workout';
      case FitnessLog.typeCalories:
        return 'Calories';
      default:
        return 'Activity';
    }
  }

  String _getUnit() {
    switch (type) {
      case FitnessLog.typeSteps:
        return 'steps';
      case FitnessLog.typeWorkout:
        return 'mins';
      case FitnessLog.typeCalories:
        return 'kcal';
      default:
        return '';
    }
  }

  IconData _getIcon() {
    switch (type) {
      case FitnessLog.typeSteps:
        return Icons.directions_walk_rounded;
      case FitnessLog.typeWorkout:
        return Icons.fitness_center_rounded;
      case FitnessLog.typeCalories:
        return Icons.local_fire_department_rounded;
      default:
        return Icons.bolt_rounded;
    }
  }

  Color _getColor() {
    switch (type) {
      case FitnessLog.typeSteps:
        return const Color(0xFF00E676); // Emerald green
      case FitnessLog.typeWorkout:
        return const Color(0xFFFF9100); // Amber orange
      case FitnessLog.typeCalories:
        return const Color(0xFFFF2D55); // Pink red
      default:
        return Colors.teal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _getColor();
    final progress = goal > 0 ? (current / goal).clamp(0.0, 1.0) : 0.0;
    final percentage = (progress * 100).toInt();

    return Expanded(
      child: Card(
        color: const Color(0xFF1E1E2C), // Sleek deep card background
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: const BorderSide(color: Colors.white10, width: 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          splashColor: color.withOpacity(0.1),
          highlightColor: color.withOpacity(0.05),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0, horizontal: 12.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Icon and Title Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(_getIcon(), color: color, size: 20),
                    const SizedBox(width: 6),
                    Text(
                      _getTitle(),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Circular Progress Gauge
                Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      height: 70,
                      width: 70,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 6,
                        backgroundColor: Colors.white.withOpacity(0.05),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                        strokeCap: StrokeCap.round,
                      ),
                    ),
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '$percentage%',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Stats Values
                Text(
                  current.toInt().toString(),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '/ ${goal.toInt()} ${_getUnit()}',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.4),
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
