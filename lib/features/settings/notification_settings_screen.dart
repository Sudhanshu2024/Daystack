import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationSettingsScreen extends ConsumerStatefulWidget {
  const NotificationSettingsScreen({super.key});

  @override
  ConsumerState<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends ConsumerState<NotificationSettingsScreen> {
  bool _masterToggle = true;
  bool _habitReminders = true;
  bool _dailySummary = true;
  bool _streakMilestones = true;
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Enable All Notifications', style: TextStyle(fontWeight: FontWeight.bold)),
            value: _masterToggle,
            onChanged: (val) => setState(() => _masterToggle = val),
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Habit Reminders'),
            value: _habitReminders && _masterToggle,
            onChanged: _masterToggle ? (val) => setState(() => _habitReminders = val) : null,
          ),
          SwitchListTile(
            title: const Text('Daily Summary'),
            value: _dailySummary && _masterToggle,
            onChanged: _masterToggle ? (val) => setState(() => _dailySummary = val) : null,
          ),
          SwitchListTile(
            title: const Text('Streak Milestones'),
            value: _streakMilestones && _masterToggle,
            onChanged: _masterToggle ? (val) => setState(() => _streakMilestones = val) : null,
          ),
          ListTile(
            title: const Text('Quiet Hours'),
            subtitle: const Text('10:00 PM - 6:00 AM (Auto-adjusted for shift workers)'),
            trailing: const Icon(Icons.edit),
            onTap: () {},
          )
        ],
      ),
    );
  }
}
