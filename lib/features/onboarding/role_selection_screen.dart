import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'onboarding_wrapper.dart';

class RoleSelectionScreen extends ConsumerWidget {
  final VoidCallback onNextForEmployee;
  final VoidCallback onNextForOther;

  const RoleSelectionScreen({
    super.key,
    required this.onNextForEmployee,
    required this.onNextForOther,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedRole = ref.watch(onboardingRoleProvider);
    final theme = Theme.of(context);

    final roles = [
      {'id': 'student', 'title': 'Student', 'icon': Icons.school_outlined},
      {'id': 'employee', 'title': 'Employee / Shift Worker', 'icon': Icons.work_outline},
      {'id': 'freelancer', 'title': 'Freelancer', 'icon': Icons.laptop_mac_outlined},
      {'id': 'custom', 'title': 'Custom (I\'ll set up myself)', 'icon': Icons.tune_outlined},
    ];

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 40),
            Text(
              "Who are you?",
              style: theme.textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "We'll customize your Daystack experience.",
              style: theme.textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
            ),
            const SizedBox(height: 40),
            Expanded(
              child: ListView.separated(
                itemCount: roles.length,
                separatorBuilder: (context, index) => const SizedBox(height: 16),
                itemBuilder: (context, index) {
                  final role = roles[index];
                  final isSelected = selectedRole == role['id'];
                  return InkWell(
                    onTap: () {
                      ref.read(onboardingRoleProvider.notifier).state = role['id'] as String;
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
                      child: Row(
                        children: [
                          Icon(role['icon'] as IconData, size: 32, 
                            color: isSelected ? theme.colorScheme.primary : Colors.grey.shade700),
                          const SizedBox(width: 20),
                          Expanded(
                            child: Text(
                              role['title'] as String,
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: isSelected ? theme.colorScheme.primary : null,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Icon(Icons.check_circle, color: theme.colorScheme.primary),
                        ],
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
                onPressed: selectedRole == null
                    ? null
                    : () {
                        if (selectedRole == 'employee') {
                          onNextForEmployee();
                        } else {
                          onNextForOther();
                        }
                      },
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
