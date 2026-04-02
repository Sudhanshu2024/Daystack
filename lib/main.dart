import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import 'core/utils/notification_scheduler.dart';
import 'data/models/models.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Init Hive
  await Hive.initFlutter();
  Hive.registerAdapter(HabitAdapter());
  Hive.registerAdapter(ShiftModelAdapter());
  Hive.registerAdapter(UserProfileAdapter());
  Hive.registerAdapter(HabitCompletionAdapter());
  Hive.registerAdapter(LifeScoreAdapter());
  
  await Hive.openBox<UserProfile>('userProfile');
  await Hive.openBox<Habit>('habits');
  await Hive.openBox<HabitCompletion>('habitCompletions');

  // Init Notifications
  await NotificationScheduler.init();
  
  // Init Ads (mock/test for now)
  MobileAds.instance.initialize();
  
  // Init RevenueCat (mock API key for development)
  await Purchases.setLogLevel(LogLevel.debug);
  // User noted to use test ID initially
  await Purchases.configure(PurchasesConfiguration("mock_api_key_replace_before_release"));

  runApp(
    const ProviderScope(
      child: DaystackApp(),
    ),
  );
}
