import 'package:habit_tracker/models/habit_model.dart';
import 'package:hive_flutter/hive_flutter.dart';

class HiveService {
  HiveService._();

  static const String _habitBoxName = 'habits_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(HabitModelAdapter());
    }
    await Hive.openBox<HabitModel>(_habitBoxName);
  }

  static Box<HabitModel> get habitsBox => Hive.box<HabitModel>(_habitBoxName);
}
