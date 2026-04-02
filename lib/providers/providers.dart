import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/models.dart';
import 'package:hive_flutter/hive_flutter.dart';

// Provides the current user profile
final userProfileProvider = StateNotifierProvider<UserProfileNotifier, UserProfile?>((ref) {
  return UserProfileNotifier();
});

class UserProfileNotifier extends StateNotifier<UserProfile?> {
  UserProfileNotifier() : super(null) {
    _load();
  }

  void _load() {
    final box = Hive.box<UserProfile>('userProfile');
    if (box.isNotEmpty) {
      state = box.getAt(0);
    }
  }

  Future<void> saveProfile(UserProfile profile) async {
    final box = Hive.box<UserProfile>('userProfile');
    if (box.isEmpty) {
      await box.add(profile);
    } else {
      await box.putAt(0, profile);
    }
    state = profile;
  }
}

// Provides all currently stored habits
final habitsProvider = StateNotifierProvider<HabitsNotifier, List<Habit>>((ref) {
  return HabitsNotifier();
});

class HabitsNotifier extends StateNotifier<List<Habit>> {
  HabitsNotifier() : super([]) {
    _load();
  }

  void _load() {
    final box = Hive.box<Habit>('habits');
    state = box.values.toList();
  }

  Future<void> addHabit(Habit habit) async {
    final box = Hive.box<Habit>('habits');
    await box.put(habit.id, habit);
    _load();
  }

  Future<void> updateHabit(Habit habit) async {
    final box = Hive.box<Habit>('habits');
    await box.put(habit.id, habit);
    _load();
  }

  Future<void> deleteHabit(String id) async {
    final box = Hive.box<Habit>('habits');
    await box.delete(id);
    _load();
  }
}

// Provides completions
final completionsProvider = StateNotifierProvider<CompletionsNotifier, List<HabitCompletion>>((ref) {
  return CompletionsNotifier();
});

class CompletionsNotifier extends StateNotifier<List<HabitCompletion>> {
  CompletionsNotifier() : super([]) {
    _load();
  }

  void _load() {
    final box = Hive.box<HabitCompletion>('habitCompletions');
    state = box.values.toList();
  }

  Future<void> toggleCompletion(String habitId, DateTime date) async {
    final box = Hive.box<HabitCompletion>('habitCompletions');
    final existing = box.values.where((c) => 
      c.habitId == habitId && 
      c.targetDate.year == date.year && 
      c.targetDate.month == date.month && 
      c.targetDate.day == date.day
    ).toList();
    
    if (existing.isNotEmpty) {
      await existing.first.delete();
    } else {
      await box.add(HabitCompletion(habitId: habitId, completedAt: DateTime.now(), targetDate: date));
    }
    _load();
  }
}
