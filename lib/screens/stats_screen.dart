import 'package:flutter/material.dart';
import 'package:habit_tracker/providers/habit_provider.dart';
import 'package:habit_tracker/utils/app_colors.dart';
import 'package:habit_tracker/widgets/progress_card.dart';
import 'package:provider/provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HabitProvider>(
      builder: (BuildContext context, HabitProvider provider, _) {
        final double completion = provider.getTodayProgress() * 100;
        return Scaffold(
          appBar: AppBar(
            title: const Text('Progress Dashboard'),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: <Widget>[
                ProgressCard(
                  title: 'Total Habits',
                  value: provider.totalHabits.toString(),
                  icon: Icons.list_alt,
                  color: AppColors.primary,
                ),
                const SizedBox(height: 12),
                ProgressCard(
                  title: 'Completed Today',
                  value: provider.completedTodayCount.toString(),
                  icon: Icons.check_circle_outline,
                  color: AppColors.success,
                ),
                const SizedBox(height: 12),
                ProgressCard(
                  title: 'Completion Percentage',
                  value: '${completion.toStringAsFixed(0)}%',
                  icon: Icons.pie_chart_outline,
                  color: Colors.orange,
                ),
                const SizedBox(height: 12),
                ProgressCard(
                  title: 'Active Streaks',
                  value: provider.activeStreaksCount.toString(),
                  icon: Icons.local_fire_department_outlined,
                  color: Colors.redAccent,
                ),
                const SizedBox(height: 12),
                ProgressCard(
                  title: 'Best Streak Ever',
                  value: '${provider.bestStreak} days',
                  icon: Icons.emoji_events_outlined,
                  color: Colors.amber.shade700,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
