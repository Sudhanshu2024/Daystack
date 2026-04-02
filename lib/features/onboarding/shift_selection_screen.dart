import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models/models.dart';
import 'onboarding_wrapper.dart';

class ShiftSelectionScreen extends ConsumerWidget {
  final VoidCallback onNext;
  final VoidCallback onBack;

  const ShiftSelectionScreen({super.key, required this.onNext, required this.onBack});

  Future<void> _pickCustomTime(BuildContext context, WidgetRef ref) async {
    final start = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 9, minute: 0),
      helpText: 'Select Shift Start Time',
    );
    if (start != null) {
      ref.read(onboardingShiftProvider.notifier).state = ShiftModel(
        shiftType: 'custom',
        startHour: start.hour,
        startMinute: start.minute,
      );
      onNext();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final selectedShift = ref.watch(onboardingShiftProvider);

    final shifts = [
      {'id': 'morning', 'title': 'Morning shift', 'subtitle': '6:00 AM – 2:00 PM', 'hour': 6},
      {'id': 'evening', 'title': 'Evening shift', 'subtitle': '2:00 PM – 10:00 PM', 'hour': 14},
      {'id': 'night', 'title': 'Night shift', 'subtitle': '10:00 PM – 6:00 AM', 'hour': 22},
    ];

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
              "What's your shift?",
              style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "This schedules your habits correctly.",
              style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: ListView(
                children: [
                  ...shifts.map((shift) {
                    final isSelected = selectedShift?.shiftType == shift['id'];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 16),
                      child: InkWell(
                        onTap: () {
                          ref.read(onboardingShiftProvider.notifier).state = ShiftModel(
                            shiftType: shift['id'] as String,
                            startHour: shift['hour'] as int,
                            startMinute: 0,
                          );
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: isSelected ? theme.colorScheme.primaryContainer.withOpacity(0.5) : theme.cardColor,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? theme.colorScheme.primary : Colors.grey.shade300,
                              width: 2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(shift['title'] as String, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                              const SizedBox(height: 4),
                              Text(shift['subtitle'] as String, style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                  TextButton.icon(
                    onPressed: () => _pickCustomTime(context, ref),
                    icon: const Icon(Icons.access_time),
                    label: const Text('Set Custom Shift Time'),
                    style: TextButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 20),
                    ),
                  )
                ],
              ),
            ),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: FilledButton(
                onPressed: selectedShift == null ? null : onNext,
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
