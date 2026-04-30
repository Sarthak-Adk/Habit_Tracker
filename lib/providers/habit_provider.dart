import 'package:flutter/material.dart';
import 'package:habit_tracker/models/habit_model.dart';
import 'package:habit_tracker/services/hive_service.dart';
import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';

class HabitProvider extends ChangeNotifier {
  HabitProvider() {
    _loadHabits();
  }

  final Uuid _uuid = const Uuid();
  final List<HabitModel> _habits = <HabitModel>[];

  List<HabitModel> get habits => List<HabitModel>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedTodayCount =>
      _habits.where((HabitModel habit) => habit.isCompletedToday).length;

  double get todayCompletionPercentage {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedTodayCount / _habits.length;
  }

  int get activeStreaksCount => _habits.where((HabitModel habit) => habit.streak > 0).length;

  int get bestStreak => _habits.fold<int>(
    0,
    (int maxStreak, HabitModel habit) =>
        habit.longestStreak > maxStreak ? habit.longestStreak : maxStreak,
  );

  void _loadHabits() {
    _habits
      ..clear()
      ..addAll(HiveService.habitsBox.values);
    for (final HabitModel habit in _habits) {
      _refreshStreakForHabit(habit);
    }
    _persistAll();
  }

  Future<void> addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) async {
    final HabitModel newHabit = HabitModel(
      id: _uuid.v4(),
      name: name.trim(),
      createdAt: DateTime.now(),
      iconCodePoint: icon.codePoint,
      colorValue: color.toARGB32(),
      completionHistory: <String, bool>{},
    );

    _habits.add(newHabit);
    await _persistAll();
  }

  Future<void> deleteHabit(String id) async {
    _habits.removeWhere((HabitModel habit) => habit.id == id);
    await _persistAll();
  }

  Future<void> updateHabit({
    required String id,
    required String name,
    required IconData icon,
    required Color color,
  }) async {
    final int index = _habits.indexWhere((HabitModel habit) => habit.id == id);
    if (index == -1) {
      return;
    }

    final HabitModel existing = _habits[index];
    _habits[index] = existing.copyWith(
      name: name.trim(),
      iconCodePoint: icon.codePoint,
      colorValue: color.toARGB32(),
    );
    await _persistAll();
  }

  Future<void> toggleHabitCompletion(String id) async {
    final int index = _habits.indexWhere((HabitModel habit) => habit.id == id);
    if (index == -1) {
      return;
    }

    final HabitModel habit = _habits[index];
    final String todayKey = HabitModel.toDateKey(DateTime.now());
    final bool currentlyCompleted = habit.completionHistory[todayKey] ?? false;
    final Map<String, bool> updatedHistory = Map<String, bool>.from(habit.completionHistory);
    updatedHistory[todayKey] = !currentlyCompleted;

    _habits[index] = habit.copyWith(completionHistory: updatedHistory);
    _refreshStreakForHabit(_habits[index]);
    await _persistAll();
  }

  int calculateStreak(HabitModel habit) {
    int streak = 0;
    DateTime cursor = DateTime.now();

    while (true) {
      final String dateKey = HabitModel.toDateKey(cursor);
      final bool done = habit.completionHistory[dateKey] ?? false;
      if (!done) {
        break;
      }
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  double getTodayProgress() => todayCompletionPercentage;

  void _refreshStreakForHabit(HabitModel habit) {
    final int current = calculateStreak(habit);
    habit.streak = current;
    if (current > habit.longestStreak) {
      habit.longestStreak = current;
    }
  }

  Future<void> _persistAll() async {
    final Box<HabitModel> box = HiveService.habitsBox;
    await box.clear();
    await box.addAll(_habits);
    notifyListeners();
  }
}
