import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/models.dart';
import 'onboarding_wrapper.dart';

class HabitPackScreen extends ConsumerStatefulWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const HabitPackScreen({super.key, required this.onNext, required this.onBack});

  @override
  ConsumerState<HabitPackScreen> createState() => _HabitPackScreenState();
}

class _HabitPackScreenState extends ConsumerState<HabitPackScreen> {
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      _initializePack();
      _initialized = true;
    }
  }

  void _initializePack() {
    final role = ref.read(onboardingRoleProvider);
    final shift = ref.read(onboardingShiftProvider);
    
    List<Habit> pack = [];
    final now = DateTime.now();

    if (role == 'student') {
      pack = [
        Habit(name: 'Review notes 20 min', type: 'build', timeSlotId: 'afternoon', frequency: 'daily', iconName: 'book', colorValue: 0xFF1D9E75, startDate: now),
        Habit(name: 'No phone during study', type: 'break', timeSlotId: 'afternoon', frequency: 'daily', iconName: 'phone_disabled', colorValue: 0xFFD85A30, startDate: now),
        Habit(name: 'Sleep before midnight', type: 'build', timeSlotId: 'night', frequency: 'daily', iconName: 'bedtime', colorValue: 0xFF5C6BC0, startDate: now),
        Habit(name: 'Drink 8 glasses water', type: 'build', timeSlotId: 'morning', frequency: 'daily', iconName: 'water_drop', colorValue: 0xFF29B6F6, startDate: now),
        Habit(name: '15 min exercise', type: 'build', timeSlotId: 'morning', frequency: 'daily', iconName: 'fitness_center', colorValue: 0xFFEF9F27, startDate: now),
        Habit(name: 'Plan tomorrow', type: 'build', timeSlotId: 'evening', frequency: 'daily', iconName: 'event', colorValue: 0xFF8E24AA, startDate: now),
      ];
    } else if (role == 'freelancer') {
      pack = [
        Habit(name: 'Start work by a set time', type: 'build', timeSlotId: 'morning', frequency: 'daily', iconName: 'alarm', colorValue: 0xFF1D9E75, startDate: now),
        Habit(name: 'Pomodoro focus block', type: 'build', timeSlotId: 'morning', frequency: 'daily', iconName: 'timer', colorValue: 0xFFEF9F27, startDate: now),
        Habit(name: 'Invoice or admin task', type: 'build', timeSlotId: 'afternoon', frequency: 'daily', iconName: 'receipt', colorValue: 0xFF5C6BC0, startDate: now),
        Habit(name: 'Move for 20 min', type: 'build', timeSlotId: 'afternoon', frequency: 'daily', iconName: 'directions_walk', colorValue: 0xFF29B6F6, startDate: now),
        Habit(name: 'End work on time', type: 'build', timeSlotId: 'evening', frequency: 'daily', iconName: 'done_all', colorValue: 0xFFD85A30, startDate: now),
        Habit(name: 'Log completed work', type: 'build', timeSlotId: 'evening', frequency: 'daily', iconName: 'list_alt', colorValue: 0xFF8E24AA, startDate: now),
      ];
    } else if (role == 'employee') {
      final sType = shift?.shiftType ?? 'morning';
      if (sType == 'morning') {
        pack = [
          Habit(name: 'Plan top 3 tasks', type: 'build', timeSlotId: 'before_shift', frequency: 'daily', iconName: 'task', colorValue: 0xFF1D9E75, startDate: now),
          Habit(name: '10 min walk at lunch', type: 'build', timeSlotId: 'lunch_break', frequency: 'daily', iconName: 'directions_walk', colorValue: 0xFF29B6F6, startDate: now),
          Habit(name: 'Inbox zero after shift', type: 'build', timeSlotId: 'after_shift', frequency: 'daily', iconName: 'mail', colorValue: 0xFFEF9F27, startDate: now),
          Habit(name: 'Read 10 pages', type: 'build', timeSlotId: 'evening', frequency: 'daily', iconName: 'menu_book', colorValue: 0xFF5C6BC0, startDate: now),
          Habit(name: 'Log one win', type: 'build', timeSlotId: 'evening', frequency: 'daily', iconName: 'emoji_events', colorValue: 0xFF8E24AA, startDate: now),
          Habit(name: 'Wind down routine', type: 'build', timeSlotId: 'evening', frequency: 'daily', iconName: 'self_improvement', colorValue: 0xFFD85A30, startDate: now),
        ];
      } else if (sType == 'evening') {
        pack = [
          Habit(name: 'Light exercise', type: 'build', timeSlotId: 'before_shift', frequency: 'daily', iconName: 'fitness_center', colorValue: 0xFF1D9E75, startDate: now),
          Habit(name: 'Healthy meal prep', type: 'build', timeSlotId: 'before_shift', frequency: 'daily', iconName: 'restaurant', colorValue: 0xFF29B6F6, startDate: now),
          Habit(name: 'Limit caffeine', type: 'break', timeSlotId: 'mid_shift_break', frequency: 'daily', iconName: 'coffee', colorValue: 0xFFD85A30, startDate: now),
          Habit(name: 'Read 10 pages', type: 'build', timeSlotId: 'after_shift', frequency: 'daily', iconName: 'menu_book', colorValue: 0xFF5C6BC0, startDate: now),
          Habit(name: 'Journal 5 min', type: 'build', timeSlotId: 'wind_down', frequency: 'daily', iconName: 'edit', colorValue: 0xFF8E24AA, startDate: now),
          Habit(name: 'Sleep by 2am', type: 'build', timeSlotId: 'wind_down', frequency: 'daily', iconName: 'bedtime', colorValue: 0xFFEF9F27, startDate: now),
        ];
      } else if (sType == 'night') {
        pack = [
          Habit(name: 'Sleep by 8am', type: 'build', timeSlotId: 'after_shift', frequency: 'daily', iconName: 'bedtime', colorValue: 0xFF1D9E75, startDate: now),
          Habit(name: 'Blackout curtains', type: 'build', timeSlotId: 'after_shift', frequency: 'daily', iconName: 'curtains', colorValue: 0xFF5C6BC0, startDate: now),
          Habit(name: 'Healthy snack', type: 'build', timeSlotId: 'before_shift', frequency: 'daily', iconName: 'apple', colorValue: 0xFF29B6F6, startDate: now),
          Habit(name: 'Hydrate every hour', type: 'build', timeSlotId: 'mid_shift', frequency: 'daily', iconName: 'water_drop', colorValue: 0xFFEF9F27, startDate: now),
          Habit(name: 'Decompress routine', type: 'build', timeSlotId: 'pre_sleep', frequency: 'daily', iconName: 'self_improvement', colorValue: 0xFF8E24AA, startDate: now),
          Habit(name: 'Avoid screens 1hr', type: 'break', timeSlotId: 'pre_sleep', frequency: 'daily', iconName: 'tv_off', colorValue: 0xFFD85A30, startDate: now),
        ];
      }
    }

    Future.microtask(() {
      if (mounted) {
        ref.read(onboardingHabitsProvider.notifier).state = pack;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final habits = ref.watch(onboardingHabitsProvider);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: widget.onBack,
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
            ),
            const SizedBox(height: 20),
            Text(
              "Here are your habits",
              style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "We've pre-selected a pack. Tap to remove any.",
              style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: habits.length + 1,
                itemBuilder: (context, index) {
                  if (index == habits.length) {
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: TextButton.icon(
                        onPressed: () {
                           ScaffoldMessenger.of(context).showSnackBar(
                             const SnackBar(content: Text('Custom habit adding in full app.')),
                           );
                        },
                        icon: const Icon(Icons.add),
                        label: const Text('Add your own'),
                      ),
                    );
                  }
                  final habit = habits[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Color(habit.colorValue).withOpacity(0.2),
                        child: Icon(Icons.star, color: Color(habit.colorValue)),
                      ),
                      title: Text(habit.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(habit.timeSlotId.replaceAll('_', ' ')),
                      trailing: IconButton(
                        icon: const Icon(Icons.remove_circle_outline, color: Colors.redAccent),
                        onPressed: () {
                          final newList = List<Habit>.from(habits)..removeAt(index);
                          ref.read(onboardingHabitsProvider.notifier).state = newList;
                        },
                      ),
                    ),
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: widget.onNext,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Continue', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
