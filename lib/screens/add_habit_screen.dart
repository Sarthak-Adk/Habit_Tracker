import 'package:flutter/material.dart';
import 'package:habit_tracker/models/habit_model.dart';
import 'package:habit_tracker/providers/habit_provider.dart';
import 'package:habit_tracker/utils/app_colors.dart';
import 'package:provider/provider.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({this.habit, super.key});

  final HabitModel? habit;

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  static const List<IconData> _iconOptions = <IconData>[
    Icons.self_improvement,
    Icons.fitness_center,
    Icons.book,
    Icons.local_drink,
    Icons.bedtime,
    Icons.code,
    Icons.directions_run,
    Icons.spa,
    Icons.edit_note,
    Icons.music_note,
    Icons.favorite,
    Icons.language,
  ];

  late final TextEditingController _nameController;
  late IconData _selectedIcon;
  late Color _selectedColor;

  bool get _isEditing => widget.habit != null;

  @override
  void initState() {
    super.initState();
    final HabitModel? existing = widget.habit;
    _nameController = TextEditingController(text: existing?.name ?? '');
    _selectedIcon = existing?.icon ?? _iconOptions.first;
    _selectedColor = existing?.color ?? AppColors.habitPalette.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveHabit() async {
    final String name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a habit name.')),
      );
      return;
    }

    final HabitProvider provider = context.read<HabitProvider>();
    if (_isEditing) {
      await provider.updateHabit(
        id: widget.habit!.id,
        name: name,
        icon: _selectedIcon,
        color: _selectedColor,
      );
    } else {
      await provider.addHabit(
        name: name,
        icon: _selectedIcon,
        color: _selectedColor,
      );
    }

    if (!mounted) {
      return;
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Habit' : 'Add Habit'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: <Widget>[
            TextField(
              controller: _nameController,
              textInputAction: TextInputAction.done,
              decoration: const InputDecoration(
                labelText: 'Habit Name',
                hintText: 'e.g. Read 20 pages',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Select Icon',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _iconOptions.map((IconData icon) {
                final bool isSelected = _selectedIcon.codePoint == icon.codePoint;
                return InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => setState(() => _selectedIcon = icon),
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: isSelected
                          ? _selectedColor.withValues(alpha: 0.2)
                          : Theme.of(context).colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(12),
                      border: isSelected ? Border.all(color: _selectedColor, width: 2) : null,
                    ),
                    child: Icon(icon, color: isSelected ? _selectedColor : null),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 20),
            Text(
              'Pick Color',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: AppColors.habitPalette.map((Color color) {
                final bool isSelected = _selectedColor.toARGB32() == color.toARGB32();
                return GestureDetector(
                  onTap: () => setState(() => _selectedColor = color),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: color,
                      border: Border.all(
                        color: isSelected ? Colors.white : Colors.transparent,
                        width: 2,
                      ),
                      boxShadow: <BoxShadow>[
                        if (isSelected)
                          const BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 28),
            FilledButton.icon(
              onPressed: _saveHabit,
              icon: const Icon(Icons.save_outlined),
              label: Text(_isEditing ? 'Update Habit' : 'Save Habit'),
            ),
          ],
        ),
      ),
    );
  }
}
