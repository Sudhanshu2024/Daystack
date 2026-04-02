import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'role_selection_screen.dart';
import 'shift_selection_screen.dart';
import 'habit_pack_screen.dart';
import 'summary_screen.dart';

import '../../data/models/models.dart';

final onboardingRoleProvider = StateProvider<String?>((ref) => null);
final onboardingShiftProvider = StateProvider<ShiftModel?>((ref) => null);
final onboardingHabitsProvider = StateProvider<List<Habit>>((ref) => []);

class OnboardingWrapper extends ConsumerStatefulWidget {
  const OnboardingWrapper({super.key});

  @override
  ConsumerState<OnboardingWrapper> createState() => _OnboardingWrapperState();
}

class _OnboardingWrapperState extends ConsumerState<OnboardingWrapper> {
  final PageController _pageController = PageController();

  void _goToPage(int page) {
    FocusScope.of(context).unfocus();
    _pageController.animateToPage(
      page,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(), 
        children: [
          RoleSelectionScreen(
            onNextForEmployee: () => _goToPage(1),
            onNextForOther: () => _goToPage(2),
          ),
          ShiftSelectionScreen(
            onNext: () => _goToPage(2),
            onBack: () => _goToPage(0),
          ),
          HabitPackScreen(
            onNext: () => _goToPage(3),
            onBack: () {
              final role = ref.read(onboardingRoleProvider);
              if (role == 'employee') {
                _goToPage(1);
              } else {
                _goToPage(0);
              }
            },
          ),
          SummaryScreen(
            onBack: () => _goToPage(2),
          ),
        ],
      ),
    );
  }
}
