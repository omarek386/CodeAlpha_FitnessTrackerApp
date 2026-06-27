import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';

import '../models/fitness_log.dart';
import '../providers/fitness_provider.dart';
import '../widgets/progress_card.dart';
import '../widgets/log_modal.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  String _activeChartMetric = FitnessLog.typeSteps;

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FitnessProvider>(context);
    final isToday = _isSameDay(provider.selectedDate, DateTime.now());

    return Scaffold(
      backgroundColor: const Color(0xFF12121A), // Deep premium dark background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'AURA FITNESS',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w900,
            letterSpacing: 2,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            tooltip: 'Edit Goals',
            onPressed: () => _showGoalsDialog(context, provider),
          ),
        ],
      ),
      body: provider.isLoading
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF00E5FF)))
          : RefreshIndicator(
              onRefresh: () => provider.loadData(),
              color: const Color(0xFF00E5FF),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Date Selector Area
                    _buildDateSelector(context, provider),
                    const SizedBox(height: 16),

                    // Metrics Gauges Row
                    Row(
                      children: [
                        ProgressCard(
                          type: FitnessLog.typeSteps,
                          current: provider.dailyAggregates[FitnessLog.typeSteps]!,
                          goal: provider.stepGoal,
                          onTap: () => _showLogModal(context, FitnessLog.typeSteps),
                        ),
                        ProgressCard(
                          type: FitnessLog.typeWorkout,
                          current: provider.dailyAggregates[FitnessLog.typeWorkout]!,
                          goal: provider.workoutGoal,
                          onTap: () => _showLogModal(context, FitnessLog.typeWorkout),
                        ),
                        ProgressCard(
                          type: FitnessLog.typeCalories,
                          current: provider.dailyAggregates[FitnessLog.typeCalories]!,
                          goal: provider.calorieGoal,
                          onTap: () => _showLogModal(context, FitnessLog.typeCalories),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Analytics Chart Container (FR-2.2, NFR-1.1)
                    _buildAnalyticsChartContainer(provider),
                    const SizedBox(height: 24),

                    // Today's Logs Title
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isToday ? "Today's Logs" : "Activity Logs",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (provider.todaysLogs.isNotEmpty)
                          Text(
                            '${provider.todaysLogs.length} entries',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 12,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Today's Logs list
                    _buildLogsList(provider),
                    const SizedBox(height: 100), // padding for FAB space
                  ],
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showLogModal(context, null),
        backgroundColor: const Color(0xFF00E5FF),
        foregroundColor: Colors.black,
        elevation: 8,
        tooltip: 'Log Activity',
        child: const Icon(Icons.add, size: 30),
      ),
    );
  }

  // Check if two dates are the same calendar day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  Widget _buildDateSelector(BuildContext context, FitnessProvider provider) {
    final dateFormat = DateFormat('EEEE, MMMM d');
    final isToday = _isSameDay(provider.selectedDate, DateTime.now());

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.02),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left, color: Colors.white70),
            onPressed: () {
              provider.changeDate(provider.selectedDate.subtract(const Duration(days: 1)));
            },
          ),
          Column(
            children: [
              Text(
                isToday ? 'Today' : DateFormat('yMMMMd').format(provider.selectedDate),
                style: const TextStyle(
                  color: Color(0xFF00E5FF),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                dateFormat.format(provider.selectedDate),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right, color: Colors.white70),
            onPressed: isToday
                ? null // Can't select dates in the future
                : () {
                    provider.changeDate(provider.selectedDate.add(const Duration(days: 1)));
                  },
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyticsChartContainer(FitnessProvider provider) {
    final activeColor = _getMetricColor(_activeChartMetric);
    final data = provider.last7DaysData;
    final double maxVal = _getMaxValue(data, _activeChartMetric);
    final double goal = _getMetricGoal(provider, _activeChartMetric);
    final double limit = (maxVal > goal ? maxVal : goal) * 1.25;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1E2C),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header with metric selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Weekly Analysis',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              // Small selector pills
              Row(
                children: [
                  FitnessLog.typeSteps,
                  FitnessLog.typeWorkout,
                  FitnessLog.typeCalories,
                ].map((type) {
                  final isSelected = _activeChartMetric == type;
                  final metricColor = _getMetricColor(type);
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: InkWell(
                      onTap: () => setState(() => _activeChartMetric = type),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: isSelected ? metricColor.withOpacity(0.15) : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isSelected ? metricColor : Colors.transparent,
                            width: 1,
                          ),
                        ),
                        child: Icon(
                          _getMetricIcon(type),
                          color: isSelected ? metricColor : Colors.white24,
                          size: 16,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Bar Chart
          SizedBox(
            height: 180,
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: limit == 0 ? 100 : limit,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchTooltipData: BarTouchTooltipData(
                    tooltipBgColor: const Color(0xFF2E2E3E),
                    tooltipRoundedRadius: 8,
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      return BarTooltipItem(
                        '${data[groupIndex].label}\n',
                        const TextStyle(
                          color: Colors.white70,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                        children: [
                          TextSpan(
                            text: '${rod.toY.toInt()} ${_getMetricUnit(_activeChartMetric)}',
                            style: TextStyle(
                              color: activeColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (double value, TitleMeta meta) {
                        final index = value.toInt();
                        if (index < 0 || index >= data.length) return const SizedBox();
                        return Padding(
                          padding: const EdgeInsets.only(top: 8.0),
                          child: Text(
                            data[index].label == 'Today' ? 'Tdy' : data[index].label,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                      reservedSize: 24,
                    ),
                  ),
                  leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                // Dashed target goal line
                extraLinesData: ExtraLinesData(
                  horizontalLines: [
                    HorizontalLine(
                      y: goal,
                      color: activeColor.withOpacity(0.3),
                      strokeWidth: 2,
                      dashArray: [5, 5],
                      label: HorizontalLineLabel(
                        show: true,
                        alignment: Alignment.topRight,
                        style: TextStyle(
                          color: activeColor.withOpacity(0.7),
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                        labelResolver: (line) => 'Goal: ${goal.toInt()}',
                      ),
                    ),
                  ],
                ),
                barGroups: data.asMap().entries.map((entry) {
                  final index = entry.key;
                  final summary = entry.value;
                  double val = 0.0;
                  if (_activeChartMetric == FitnessLog.typeSteps) val = summary.steps;
                  if (_activeChartMetric == FitnessLog.typeWorkout) val = summary.workout;
                  if (_activeChartMetric == FitnessLog.typeCalories) val = summary.calories;

                  // High-scan visually satisfying rods
                  final reachedGoal = val >= goal;
                  return BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(
                        toY: val,
                        color: reachedGoal ? activeColor : activeColor.withOpacity(0.65),
                        width: 14,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(6),
                          topRight: Radius.circular(6),
                        ),
                        backDrawRodData: BackgroundBarChartRodData(
                          show: true,
                          toY: limit,
                          color: Colors.white.withOpacity(0.02),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLogsList(FitnessProvider provider) {
    if (provider.todaysLogs.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(vertical: 40),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.01),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          children: [
            Icon(Icons.spa_outlined, color: Colors.white.withOpacity(0.2), size: 48),
            const SizedBox(height: 12),
            Text(
              'A blank slate!',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Log steps, workouts, or meals to start tracking.',
              style: TextStyle(
                color: Colors.white.withOpacity(0.35),
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: provider.todaysLogs.length,
      separatorBuilder: (context, index) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final log = provider.todaysLogs[index];
        final color = _getMetricColor(log.type);
        final formatTime = DateFormat('h:mm a').format(log.timestamp);

        return Dismissible(
          key: Key(log.id.toString()),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: const Color(0xFFFF2D55),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.delete_sweep_rounded, color: Colors.white, size: 28),
          ),
          onDismissed: (direction) {
            if (log.id != null) {
              provider.deleteLog(log.id!);
            }
          },
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E2C),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.04)),
            ),
            child: Row(
              children: [
                // Icon ring
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    _getMetricIcon(log.type),
                    color: color,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),

                // Text labels
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        log.details,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        formatTime,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.35),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                // Aggregated values
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${log.value.toInt()}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _getMetricUnit(log.type),
                      style: TextStyle(
                        color: color.withOpacity(0.8),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showLogModal(BuildContext context, String? type) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LogModal(initialType: type),
    );
  }

  void _showGoalsDialog(BuildContext context, FitnessProvider provider) {
    final stepsCtrl = TextEditingController(text: provider.stepGoal.toInt().toString());
    final workoutCtrl = TextEditingController(text: provider.workoutGoal.toInt().toString());
    final calorieCtrl = TextEditingController(text: provider.calorieGoal.toInt().toString());
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E2C),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Modify Daily Targets',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: stepsCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Steps Goal',
                  labelStyle: TextStyle(color: Color(0xFF00E676)),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white12)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFF00E676))),
                ),
                validator: (val) {
                  if (val == null || int.tryParse(val) == null || int.parse(val) <= 0) {
                    return 'Enter positive step target';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: workoutCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Workout Goal (mins)',
                  labelStyle: TextStyle(color: Color(0xFFFF9100)),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white12)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFFF9100))),
                ),
                validator: (val) {
                  if (val == null || int.tryParse(val) == null || int.parse(val) <= 0) {
                    return 'Enter positive duration target';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: calorieCtrl,
                keyboardType: TextInputType.number,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Calorie Goal (kcal)',
                  labelStyle: TextStyle(color: Color(0xFFFF2D55)),
                  enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.white12)),
                  focusedBorder: UnderlineInputBorder(borderSide: BorderSide(color: Color(0xFFFF2D55))),
                ),
                validator: (val) {
                  if (val == null || int.tryParse(val) == null || int.parse(val) <= 0) {
                    return 'Enter positive calorie target';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            child: const Text('CANCEL', style: TextStyle(color: Colors.white54)),
            onPressed: () => Navigator.of(ctx).pop(),
          ),
          TextButton(
            child: const Text('SAVE', style: TextStyle(color: Color(0xFF00E5FF), fontWeight: FontWeight.bold)),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                provider.updateGoals(
                  double.parse(stepsCtrl.text),
                  double.parse(workoutCtrl.text),
                  double.parse(calorieCtrl.text),
                );
                Navigator.of(ctx).pop();
              }
            },
          ),
        ],
      ),
    );
  }

  // Helpers
  double _getMaxValue(List<DailySummary> data, String metric) {
    double max = 0.0;
    for (var item in data) {
      double val = 0.0;
      if (metric == FitnessLog.typeSteps) val = item.steps;
      if (metric == FitnessLog.typeWorkout) val = item.workout;
      if (metric == FitnessLog.typeCalories) val = item.calories;
      if (val > max) max = val;
    }
    return max;
  }

  double _getMetricGoal(FitnessProvider provider, String metric) {
    if (metric == FitnessLog.typeSteps) return provider.stepGoal;
    if (metric == FitnessLog.typeWorkout) return provider.workoutGoal;
    if (metric == FitnessLog.typeCalories) return provider.calorieGoal;
    return 100.0;
  }

  Color _getMetricColor(String type) {
    switch (type) {
      case FitnessLog.typeSteps:
        return const Color(0xFF00E676);
      case FitnessLog.typeWorkout:
        return const Color(0xFFFF9100);
      case FitnessLog.typeCalories:
        return const Color(0xFFFF2D55);
      default:
        return Colors.teal;
    }
  }

  IconData _getMetricIcon(String type) {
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

  String _getMetricUnit(String type) {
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
}
