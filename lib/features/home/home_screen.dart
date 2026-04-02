import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:collection/collection.dart';
import '../../data/models/models.dart';
import '../../providers/providers.dart';
import '../../core/utils/shift_calculator.dart';
import '../../core/utils/stats_engine.dart';
import 'progress_ring.dart';
import 'life_score_card.dart';
import 'habit_tile.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final DateTime _today = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final userProfile = ref.watch(userProfileProvider);
    final allHabits = ref.watch(habitsProvider);
    final completions = ref.watch(completionsProvider);

    // Calculate Completion %
    final progress = StatsEngine.calculateDailyCompletion(_today, allHabits, completions);
    
    // Calculate LifeScore
    final score = StatsEngine.calculateLifeScore(allHabits, completions, _today.subtract(const Duration(days: 7)));

    // Group habits by slot
    final typeStr = userProfile?.shift?.shiftType ?? 'custom';
    final ShiftType sType = _parseShiftType(typeStr);
    final slotConfig = ShiftCalculator.getSlotConfig(sType);

    final groupedHabits = groupBy(allHabits, (Habit h) => h.timeSlotId);

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar.large(
            title: const Text('Today'),
            actions: [
              IconButton(icon: const Icon(Icons.person), onPressed: () {
                context.push('/profile');
              }), // Profile
              IconButton(icon: const Icon(Icons.bar_chart), onPressed: () {
                context.push('/stats');
              }),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
              child: Row(
                children: [
                  ProgressRing(
                    progress: progress,
                    activeColor: theme.colorScheme.primary,
                    backgroundColor: theme.colorScheme.primaryContainer.withOpacity(0.4),
                  ),
                  const SizedBox(width: 24),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Great work!', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                        const SizedBox(height: 4),
                        Text('You are on a 12 day streak. Keep it up!', style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600])),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: LifeScoreCard(score: score),
            ),
          ),
          const SliverPadding(padding: EdgeInsets.only(top: 24)),
          
          ...slotConfig.slots.map((slot) {
            final slotHabits = groupedHabits[slot.id] ?? [];
            if (slotHabits.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

            return SliverMainAxisGroup(
              slivers: [
                SliverPersistentHeader(
                  pinned: true,
                  delegate: _SlotHeaderDelegate(slot.name, theme),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final habit = slotHabits[index];
                        final isCompleted = completions.any((c) => 
                          c.habitId == habit.id && 
                          c.targetDate.year == _today.year && 
                          c.targetDate.month == _today.month && 
                          c.targetDate.day == _today.day
                        );
                        return HabitTile(
                          habit: habit,
                          isCompleted: isCompleted,
                          onToggle: () {
                            ref.read(completionsProvider.notifier).toggleCompletion(habit.id, _today);
                          },
                        );
                      },
                      childCount: slotHabits.length,
                    ),
                  ),
                ),
              ],
            );
          }),
          
          const SliverPadding(padding: EdgeInsets.only(bottom: 100)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/edit-habit');
        },
        icon: const Icon(Icons.add),
        label: const Text('Add Habit'),
      ),
    );
  }

  ShiftType _parseShiftType(String str) {
    if (str == 'morning') return ShiftType.morning;
    if (str == 'evening') return ShiftType.evening;
    if (str == 'night') return ShiftType.night;
    return ShiftType.custom;
  }
}

class _SlotHeaderDelegate extends SliverPersistentHeaderDelegate {
  final String title;
  final ThemeData theme;

  _SlotHeaderDelegate(this.title, this.theme);

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: theme.scaffoldBackgroundColor.withOpacity(0.95),
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      alignment: Alignment.centerLeft,
      child: Text(
        title.toUpperCase(),
        style: theme.textTheme.labelLarge?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  @override
  double get maxExtent => 50;
  @override
  double get minExtent => 50;
  @override
  bool shouldRebuild(covariant _SlotHeaderDelegate oldDelegate) => oldDelegate.title != title;
}
