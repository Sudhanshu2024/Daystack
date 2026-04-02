import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../data/models/models.dart';
import '../../providers/providers.dart';
import 'onboarding_wrapper.dart';

class SummaryScreen extends ConsumerWidget {
  final VoidCallback onBack;

  const SummaryScreen({super.key, required this.onBack});

  Future<void> _completeOnboarding(BuildContext context, WidgetRef ref) async {
    final role = ref.read(onboardingRoleProvider) ?? 'custom';
    final shift = ref.read(onboardingShiftProvider);
    final habits = ref.read(onboardingHabitsProvider);

    final profile = UserProfile(
      role: role,
      shift: shift,
      onboardingComplete: true,
    );
    await ref.read(userProfileProvider.notifier).saveProfile(profile);

    for (final h in habits) {
      await ref.read(habitsProvider.notifier).addHabit(h);
    }

    if (context.mounted) {
      context.go('/');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
              onPressed: onBack,
              padding: EdgeInsets.zero,
              alignment: Alignment.centerLeft,
            ),
            const SizedBox(height: 20),
            Text(
              "You're all set!",
              style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Here is what your day looks like.",
              style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),
            Expanded(
              child: ListView.builder(
                itemCount: habits.length,
                itemBuilder: (context, index) {
                  final habit = habits[index];
                  return ListTile(
                    leading: Icon(Icons.check_circle, color: theme.colorScheme.primary),
                    title: Text(habit.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text(habit.timeSlotId.replaceAll('_', ' ')),
                  );
                },
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: () => _completeOnboarding(context, ref),
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: const Text('Start today', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
