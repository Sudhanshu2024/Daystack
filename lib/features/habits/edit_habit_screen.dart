import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart';
import '../../data/models/models.dart';
import '../../providers/providers.dart';
import '../../core/utils/shift_calculator.dart';
import '../../core/utils/notification_scheduler.dart';

class EditHabitScreen extends ConsumerStatefulWidget {
  final Habit? existingHabit;

  const EditHabitScreen({super.key, this.existingHabit});

  @override
  ConsumerState<EditHabitScreen> createState() => _EditHabitScreenState();
}

class _EditHabitScreenState extends ConsumerState<EditHabitScreen> {
  late TextEditingController _nameController;
  late TextEditingController _noteController;
  late String _selectedType;
  String? _selectedTimeSlot;
  late String _selectedFrequency;
  late int _selectedColor;
  late String _selectedIcon;
  late String _selectedSound;
  late DateTime _startDate;
  late int _durationMinutes;
  
  final AudioPlayer _player = AudioPlayer();

  final List<int> _colors = [0xFF1D9E75, 0xFFEF9F27, 0xFFD85A30, 0xFF5C6BC0, 0xFF29B6F6, 0xFF8E24AA];
  final List<String> _icons = ['star', 'fitness_center', 'book', 'water_drop', 'bedtime', 'work', 'favorite', 'emoji_events'];
  final List<String> _sounds = ['default', 'gentle_bell', 'soft_piano', 'birds', 'motivational_chime', 'deep_gong', 'water_drop', 'soft_pop', 'wind_chime', 'vibrate_only'];

  @override
  void initState() {
    super.initState();
    final h = widget.existingHabit;
    _nameController = TextEditingController(text: h?.name ?? '');
    _noteController = TextEditingController(text: h?.note ?? '');
    _selectedType = h?.type ?? 'build';
    _selectedTimeSlot = h?.timeSlotId;
    _selectedFrequency = h?.frequency ?? 'daily';
    _selectedColor = h?.colorValue ?? _colors.first;
    _selectedIcon = h?.iconName ?? _icons.first;
    _selectedSound = h?.soundAsset ?? 'default';
    _startDate = h?.startDate ?? DateTime.now();
    _durationMinutes = h?.durationMinutes ?? 0;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    _player.dispose();
    super.dispose();
  }

  void _playSound(String name) async {
    if (name == 'default' || name == 'vibrate_only') return;
    try {
      await _player.setAsset('assets/sounds/$name.mp3');
      _player.play();
    } catch (_) {}
  }

  void _save() async {
    if (_nameController.text.trim().isEmpty || _selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields.')));
      return;
    }

    final newHabit = Habit(
      id: widget.existingHabit?.id,
      name: _nameController.text.trim(),
      type: _selectedType,
      timeSlotId: _selectedTimeSlot!,
      frequency: _selectedFrequency,
      note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      iconName: _selectedIcon,
      colorValue: _selectedColor,
      isPaused: widget.existingHabit?.isPaused ?? false,
      startDate: _startDate,
      soundAsset: _selectedSound,
      durationMinutes: _selectedType == 'timed' ? _durationMinutes : 0,
    );

    if (widget.existingHabit == null) {
      await ref.read(habitsProvider.notifier).addHabit(newHabit);
    } else {
      await ref.read(habitsProvider.notifier).updateHabit(newHabit);
    }
    
    final profile = ref.read(userProfileProvider);
    if (profile?.shift != null) {
      await NotificationScheduler.scheduleHabitReminder(
        habit: newHabit,
        shift: profile!.shift!,
        date: DateTime.now(), // Real app would offset this correctly
      );
    }

    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final profile = ref.watch(userProfileProvider);
    
    final typeStr = profile?.shift?.shiftType ?? 'custom';
    final ShiftType sType = typeStr == 'morning' ? ShiftType.morning :
                            typeStr == 'evening' ? ShiftType.evening :
                            typeStr == 'night' ? ShiftType.night : ShiftType.custom;
    final slotConfig = ShiftCalculator.getSlotConfig(sType);
    
    if (_selectedTimeSlot == null && slotConfig.slots.isNotEmpty) {
      _selectedTimeSlot = slotConfig.slots.first.id;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existingHabit == null ? 'New Habit' : 'Edit Habit'),
        actions: [
          TextButton(
            onPressed: _save,
            child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Habit Name', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 24),
            Text('Time Slot', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedTimeSlot,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: slotConfig.slots.map((s) => DropdownMenuItem(value: s.id, child: Text(s.name))).toList(),
              onChanged: (val) => setState(() => _selectedTimeSlot = val),
            ),
            const SizedBox(height: 24),
            Text('Sound', style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedSound,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: _sounds.map((s) => DropdownMenuItem(value: s, child: Text(s.replaceAll('_', ' ')))).toList(),
              onChanged: (val) {
                setState(() => _selectedSound = val!);
                _playSound(val!);
              },
            ),
          ],
        ),
      ),
    );
  }
}
