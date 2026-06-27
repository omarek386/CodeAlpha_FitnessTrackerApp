import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/fitness_log.dart';
import '../providers/fitness_provider.dart';

class LogModal extends StatefulWidget {
  final String? initialType;
  const LogModal({super.key, this.initialType});

  @override
  State<LogModal> createState() => _LogModalState();
}

class _LogModalState extends State<LogModal> {
  final _formKey = GlobalKey<FormState>();
  late String _selectedType;
  final _valueController = TextEditingController();
  final _detailsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _selectedType = widget.initialType ?? FitnessLog.typeSteps;
  }

  @override
  void dispose() {
    _valueController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  String _getValueLabel() {
    switch (_selectedType) {
      case FitnessLog.typeSteps:
        return 'Steps Count';
      case FitnessLog.typeWorkout:
        return 'Duration (minutes)';
      case FitnessLog.typeCalories:
        return 'Calories (kcal)';
      default:
        return 'Value';
    }
  }

  String _getDetailsLabel() {
    switch (_selectedType) {
      case FitnessLog.typeSteps:
        return 'Optional Notes (e.g. Morning Walk)';
      case FitnessLog.typeWorkout:
        return 'Activity Type (e.g. Running, Yoga)';
      case FitnessLog.typeCalories:
        return 'Meal/Item (e.g. Lunch, Smoothie)';
      default:
        return 'Details';
    }
  }

  IconData _getTypeIcon(String type) {
    switch (type) {
      case FitnessLog.typeSteps:
        return Icons.directions_walk;
      case FitnessLog.typeWorkout:
        return Icons.fitness_center;
      case FitnessLog.typeCalories:
        return Icons.local_fire_department;
      default:
        return Icons.add;
    }
  }

  Color _getTypeColor(String type) {
    switch (type) {
      case FitnessLog.typeSteps:
        return const Color(0xFF00E676); // Emerald Green
      case FitnessLog.typeWorkout:
        return const Color(0xFFFF9100); // Orange
      case FitnessLog.typeCalories:
        return const Color(0xFFFF2D55); // Pink/Red
      default:
        return Colors.teal;
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final provider = Provider.of<FitnessProvider>(context, listen: false);
      final value = double.parse(_valueController.text);
      final details = _detailsController.text.trim().isEmpty
          ? (_selectedType == FitnessLog.typeSteps ? 'Daily Foot Traffic' : 'General')
          : _detailsController.text.trim();

      provider.addLog(_selectedType, value, details);
      Navigator.of(context).pop();

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(_getTypeIcon(_selectedType), color: Colors.white),
              const SizedBox(width: 12),
              Text(
                'Logged $value ${_selectedType == FitnessLog.typeSteps ? "steps" : _selectedType == FitnessLog.typeWorkout ? "mins of workout" : "kcal"}!',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),
          backgroundColor: _getTypeColor(_selectedType),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedColor = _getTypeColor(_selectedType);

    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        top: 24,
        left: 24,
        right: 24,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF1E1E2C), // Sleek deep card background
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(28),
          topRight: Radius.circular(28),
        ),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Bottom sheet indicator bar
              Center(
                child: Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Text(
                'Log Daily Activity',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),

              // Segmented type tabs
              Row(
                children: [
                  FitnessLog.typeSteps,
                  FitnessLog.typeWorkout,
                  FitnessLog.typeCalories,
                ].map((type) {
                  final isSelected = _selectedType == type;
                  final activeColor = _getTypeColor(type);
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: InkWell(
                        onTap: () {
                          setState(() {
                            _selectedType = type;
                            _valueController.clear();
                          });
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            gradient: isSelected
                                ? LinearGradient(
                                    colors: [activeColor, activeColor.withOpacity(0.7)],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : null,
                            color: isSelected ? null : Colors.white.withOpacity(0.04),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? activeColor.withOpacity(0.8) : Colors.white10,
                              width: 1.5,
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                _getTypeIcon(type),
                                color: isSelected ? Colors.white : Colors.white54,
                                size: 24,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                type.toUpperCase(),
                                style: TextStyle(
                                  color: isSelected ? Colors.white : Colors.white54,
                                  fontSize: 12,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),

              // Value Entry Field (FR-1.2 Validation)
              TextFormField(
                controller: _valueController,
                keyboardType: TextInputType.numberWithOptions(
                  decimal: _selectedType != FitnessLog.typeSteps,
                ),
                style: const TextStyle(color: Colors.white, fontSize: 18),
                decoration: InputDecoration(
                  labelText: _getValueLabel(),
                  labelStyle: TextStyle(color: selectedColor.withOpacity(0.8)),
                  prefixIcon: Icon(_getTypeIcon(_selectedType), color: selectedColor),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.white12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: selectedColor, width: 2),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFFF2D55)),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFFF2D55), width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.02),
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter a value';
                  }
                  final numVal = num.tryParse(val.trim());
                  if (numVal == null) {
                    return 'Please enter a valid number';
                  }
                  if (numVal <= 0) {
                    return 'Value must be greater than 0';
                  }
                  if (_selectedType == FitnessLog.typeSteps && val.contains('.')) {
                    return 'Steps must be a whole number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Details Entry Field (FR-1.2 Validation)
              TextFormField(
                controller: _detailsController,
                textCapitalization: TextCapitalization.sentences,
                style: const TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  labelText: _getDetailsLabel(),
                  labelStyle: TextStyle(color: Colors.white.withOpacity(0.4)),
                  prefixIcon: Icon(Icons.edit_note, color: Colors.white.withOpacity(0.4)),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Colors.white12),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide(color: selectedColor),
                  ),
                  errorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFFF2D55)),
                  ),
                  focusedErrorBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFFFF2D55), width: 2),
                  ),
                  filled: true,
                  fillColor: Colors.white.withOpacity(0.02),
                ),
                validator: (val) {
                  if (_selectedType != FitnessLog.typeSteps) {
                    if (val == null || val.trim().isEmpty) {
                      return 'This field is required';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),

              // Save button
              ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: selectedColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                  shadowColor: selectedColor.withOpacity(0.4),
                ),
                child: const Text(
                  'SAVE ENTRY',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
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
