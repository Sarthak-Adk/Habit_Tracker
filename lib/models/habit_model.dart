import 'package:flutter/material.dart';
import 'package:hive/hive.dart';

class HabitModel {
  HabitModel({
    required this.id,
    required this.name,
    required this.createdAt,
    required this.iconCodePoint,
    required this.colorValue,
    required this.completionHistory,
  });

  final String id;

  String name;

  final DateTime createdAt;

  int iconCodePoint;

  int colorValue;

  Map<String, bool> completionHistory;

  int streak = 0;

  int longestStreak = 0;

  IconData get icon => IconData(iconCodePoint, fontFamily: 'MaterialIcons');
  Color get color => Color(colorValue);

  String get todayKey {
    final DateTime now = DateTime.now();
    return _toDateKey(now);
  }

  bool get isCompletedToday => completionHistory[todayKey] ?? false;

  HabitModel copyWith({
    String? name,
    int? iconCodePoint,
    int? colorValue,
    Map<String, bool>? completionHistory,
    int? streak,
    int? longestStreak,
  }) {
    return HabitModel(
      id: id,
      name: name ?? this.name,
      createdAt: createdAt,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      colorValue: colorValue ?? this.colorValue,
      completionHistory: completionHistory ?? Map<String, bool>.from(this.completionHistory),
    )
      ..streak = streak ?? this.streak
      ..longestStreak = longestStreak ?? this.longestStreak;
  }

  static String toDateKey(DateTime date) => _toDateKey(date);

  static String _toDateKey(DateTime date) {
    final DateTime normalized = DateTime(date.year, date.month, date.day);
    return normalized.toIso8601String().split('T').first;
  }
}

class HabitModelAdapter extends TypeAdapter<HabitModel> {
  @override
  final int typeId = 0;

  @override
  HabitModel read(BinaryReader reader) {
    final String id = reader.readString();
    final String name = reader.readString();
    final DateTime createdAt = DateTime.fromMillisecondsSinceEpoch(reader.readInt());
    final int iconCodePoint = reader.readInt();
    final int colorValue = reader.readInt();
    final Map<dynamic, dynamic> rawHistory = reader.readMap();
    final int streak = reader.readInt();
    final int longestStreak = reader.readInt();

    final HabitModel habit = HabitModel(
      id: id,
      name: name,
      createdAt: createdAt,
      iconCodePoint: iconCodePoint,
      colorValue: colorValue,
      completionHistory: rawHistory.map(
        (dynamic key, dynamic value) => MapEntry(key as String, value as bool),
      ),
    );
    habit.streak = streak;
    habit.longestStreak = longestStreak;
    return habit;
  }

  @override
  void write(BinaryWriter writer, HabitModel obj) {
    writer.writeString(obj.id);
    writer.writeString(obj.name);
    writer.writeInt(obj.createdAt.millisecondsSinceEpoch);
    writer.writeInt(obj.iconCodePoint);
    writer.writeInt(obj.colorValue);
    writer.writeMap(obj.completionHistory);
    writer.writeInt(obj.streak);
    writer.writeInt(obj.longestStreak);
  }
}
