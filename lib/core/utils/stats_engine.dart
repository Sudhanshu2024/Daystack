import '../../data/models/models.dart';

class StatsEngine {
  /// Calculates honest completion % for a given date
  static double calculateDailyCompletion(DateTime date, List<Habit> allHabits, List<HabitCompletion> completions) {
    final activeHabits = allHabits.where((h) {
      if (h.isPaused) return false;
      final start = DateTime(h.startDate.year, h.startDate.month, h.startDate.day);
      final query = DateTime(date.year, date.month, date.day);
      if (query.isBefore(start)) return false;
      return true; // Simplified
    }).toList();

    if (activeHabits.isEmpty) return 0.0;

    int completedCount = 0;
    for (final h in activeHabits) {
      final isCompleted = completions.any((c) => 
        c.habitId == h.id && 
        c.targetDate.year == date.year && 
        c.targetDate.month == date.month && 
        c.targetDate.day == date.day
      );
      if (isCompleted) completedCount++;
    }

    return completedCount / activeHabits.length;
  }

  static int calculateCurrentStreak(List<Habit> habits, List<HabitCompletion> completions, DateTime today) {
    DateTime current = DateTime(today.year, today.month, today.day).subtract(const Duration(days: 1));
    int streak = 0;
    
    // Evaluate yesterday backwards
    while (true) {
      bool isComplete = _isDayCompleted(current, habits, completions);
      bool isRecovered = _isDayRecovered(current, completions);
      
      if (isComplete || isRecovered) {
        streak++;
        current = current.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    
    // Check if today is completed (adds 1 to the streak)
    if (_isDayCompleted(today, habits, completions)) {
      streak++;
    }
    
    return streak;
  }

  static int calculateBestStreak(List<Habit> habits, List<HabitCompletion> completions) {
    if (completions.isEmpty) return 0;
    
    // A simplified best streak logic tracing through the last 365 days
    int best = 0;
    int current = 0;
    DateTime start = DateTime.now().subtract(const Duration(days: 365));
    DateTime today = DateTime.now();

    for (int i = 0; i <= 365; i++) {
      DateTime date = start.add(Duration(days: i));
      if (_isDayCompleted(date, habits, completions) || _isDayRecovered(date, completions)) {
        current++;
        if (current > best) best = current;
      } else {
        if (date.isBefore(DateTime(today.year, today.month, today.day))) {
           current = 0;
        }
      }
    }
    return best;
  }

  static bool _isDayCompleted(DateTime date, List<Habit> habits, List<HabitCompletion> completions) {
    double comp = calculateDailyCompletion(date, habits, completions);
    return comp >= 1.0; 
  }

  static bool _isDayRecovered(DateTime date, List<HabitCompletion> completions) {
    final targets = completions.where((c) => 
      c.targetDate.year == date.year && 
      c.targetDate.month == date.month && 
      c.targetDate.day == date.day
    ).toList();
    
    int lateRecoveries = targets.where((c) {
      final nextDayStart = DateTime(date.year, date.month, date.day).add(const Duration(days: 1));
      return c.completedAt.isAfter(nextDayStart);
    }).length;

    return lateRecoveries >= 2;
  }

  static LifeScore calculateLifeScore(List<Habit> habits, List<HabitCompletion> pastWeekCompletions, DateTime weekStart) {
    return LifeScore(weekStartDate: weekStart, mind: 0.8, body: 0.7, work: 0.9); 
  }
}
