import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../database/db_helper.dart';
import '../models/fitness_log.dart';

class DailySummary {
  final DateTime date;
  final double steps;
  final double workout;
  final double calories;
  final String label;

  DailySummary({
    required this.date,
    required this.steps,
    required this.workout,
    required this.calories,
    required this.label,
  });
}

class FitnessProvider extends ChangeNotifier {
  final DatabaseHelper _dbHelper = DatabaseHelper.instance;

  List<FitnessLog> _todaysLogs = [];
  Map<String, double> _dailyAggregates = {
    FitnessLog.typeSteps: 0.0,
    FitnessLog.typeWorkout: 0.0,
    FitnessLog.typeCalories: 0.0,
  };
  List<Map<String, dynamic>> _rawWeeklyAggregates = [];

  double _stepGoal = 10000;
  double _workoutGoal = 30; // in minutes
  double _calorieGoal = 2000; // in kcal
  bool _isLoading = false;
  DateTime _selectedDate = DateTime.now();

  // Getters
  List<FitnessLog> get todaysLogs => _todaysLogs;
  Map<String, double> get dailyAggregates => _dailyAggregates;
  double get stepGoal => _stepGoal;
  double get workoutGoal => _workoutGoal;
  double get calorieGoal => _calorieGoal;
  bool get isLoading => _isLoading;
  DateTime get selectedDate => _selectedDate;

  double get stepsProgress => _dailyAggregates[FitnessLog.typeSteps]! / _stepGoal;
  double get workoutProgress => _dailyAggregates[FitnessLog.typeWorkout]! / _workoutGoal;
  double get caloriesProgress => _dailyAggregates[FitnessLog.typeCalories]! / _calorieGoal;

  // Constructor
  FitnessProvider() {
    loadData();
  }

  // Load all logs, daily sums, and weekly aggregated trends
  Future<void> loadData() async {
    _isLoading = true;
    notifyListeners();

    try {
      _todaysLogs = await _dbHelper.getLogsForDate(_selectedDate);
      _dailyAggregates = await _dbHelper.getDailyAggregation(_selectedDate);
      _rawWeeklyAggregates = await _dbHelper.getWeeklyAggregation(_selectedDate);
    } catch (e) {
      debugPrint("Error loading fitness data: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Change selected date (allows viewing history)
  void changeDate(DateTime date) {
    _selectedDate = date;
    loadData();
  }

  // Add a new activity log
  Future<void> addLog(String type, double value, String details) async {
    final log = FitnessLog(
      type: type,
      value: value,
      details: details,
      timestamp: DateTime.now(), // log at current time
    );

    await _dbHelper.insertLog(log);
    await loadData();
  }

  // Delete a log
  Future<void> deleteLog(int id) async {
    await _dbHelper.deleteLog(id);
    await loadData();
  }

  // Update goals
  void updateGoals(double steps, double workout, double calories) {
    _stepGoal = steps;
    _workoutGoal = workout;
    _calorieGoal = calories;
    notifyListeners();
  }

  // Generate complete 7 days list ending on selectedDate (filling in zeros for missing dates)
  List<DailySummary> get last7DaysData {
    final List<DailySummary> list = [];
    final DateFormat formatter = DateFormat('E'); // Day name label (e.g. Mon, Tue)
    final DateFormat keyFormatter = DateFormat('yyyy-MM-dd');

    for (int i = 6; i >= 0; i--) {
      final day = _selectedDate.subtract(Duration(days: i));
      final dateKey = keyFormatter.format(day);
      final label = i == 0 ? 'Today' : formatter.format(day);

      double steps = 0.0;
      double workout = 0.0;
      double calories = 0.0;

      // Extract values from aggregated queries
      for (var row in _rawWeeklyAggregates) {
        if (row['log_date'] == dateKey) {
          final type = row['type'] as String;
          final total = (row['total'] as num?)?.toDouble() ?? 0.0;
          if (type == FitnessLog.typeSteps) steps = total;
          if (type == FitnessLog.typeWorkout) workout = total;
          if (type == FitnessLog.typeCalories) calories = total;
        }
      }

      list.add(DailySummary(
        date: day,
        steps: steps,
        workout: workout,
        calories: calories,
        label: label,
      ));
    }

    return list;
  }
}
