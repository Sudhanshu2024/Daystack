import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../providers/providers.dart';
import '../../data/models/models.dart';
import 'package:go_router/go_router.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider);
    if (profile == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final theme = Theme.of(context);
    final isEmployee = profile.role == 'employee';
    
    return Scaffold(
      appBar: AppBar(title: const Text('Profile & Settings')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Card(
             child: ListTile(
               leading: const Icon(Icons.person),
               title: const Text('Current Role'),
               subtitle: Text(profile.role.toUpperCase()),
             ),
          ),
          const SizedBox(height: 16),
          if (isEmployee) ...[
            Text('Shift Settings', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
               child: ListTile(
                 leading: const Icon(Icons.work),
                 title: const Text('Current Shift'),
                 subtitle: Text(profile.shift?.shiftType.toUpperCase() ?? 'Not set'),
                 trailing: const Icon(Icons.edit),
                 onTap: () {
                    _editShift(context, ref, profile);
                 },
               ),
            ),
            const SizedBox(height: 16),
          ],
          
          Text('App Settings', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.notifications),
                  title: const Text('Notifications'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/notifications-settings'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.star),
                  title: const Text('Upgrade to Pro'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => context.push('/paywall'),
                ),
              ],
            ),
          )
        ],
      )
    );
  }
  
  void _editShift(BuildContext context, WidgetRef ref, UserProfile profile) {
     showDialog(context: context, builder: (context) {
       return AlertDialog(
         title: const Text('Change Shift'),
         content: Column(
           mainAxisSize: MainAxisSize.min,
           children: ['morning', 'evening', 'night', 'custom'].map((s) {
             return ListTile(
               title: Text(s.toUpperCase()),
               onTap: () async {
                 final newProfile = UserProfile(role: profile.role, shift: ShiftModel(shiftType: s, startHour: 9, startMinute: 0), onboardingComplete: profile.onboardingComplete);
                 await ref.read(userProfileProvider.notifier).saveProfile(newProfile);
                 if (context.mounted) Navigator.pop(context);
               },
             );
           }).toList(),
         )
       );
     });
  }
}
