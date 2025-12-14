import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:prosync/app/navigation/auth_gate.dart';
import 'package:prosync/app/providers/calendar_provider.dart';
import 'package:prosync/app/providers/theme_provider.dart';
import 'package:prosync/app/theme/app_theme.dart';
import 'package:prosync/features/home/providers/quote_provider.dart';
import 'package:prosync/features/onboarding/providers/auth_provider.dart';
import 'package:prosync/features/quests/providers/quest_provider.dart';
import 'package:prosync/features/mood_tracker/providers/mood_provider.dart';
import 'package:prosync/features/quests/providers/daily_task_provider.dart';
import 'package:prosync/features/squads/providers/squad_provider.dart';
import 'package:prosync/features/notifications/providers/notification_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProSyncApp());
}

class ProSyncApp extends StatelessWidget {
  const ProSyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => QuoteProvider()),
        ChangeNotifierProvider(create: (_) => CalendarProvider()),
        ChangeNotifierProvider(create: (_) => SquadProvider()),
        ChangeNotifierProxyProvider2<AuthProvider, SquadProvider,
            DailyTaskProvider>(
          create: (context) => DailyTaskProvider(),
          update: (context, auth, squad, previous) =>
              previous!..updateUser(auth, squad),
        ),
        ChangeNotifierProxyProvider<AuthProvider, MoodProvider>(
          create: (context) => MoodProvider(authProvider: null),
          update: (context, auth, previous) => previous!..updateUser(auth),
        ),
        ChangeNotifierProxyProvider<AuthProvider, QuestProvider>(
          create: (context) => QuestProvider(authProvider: null),
          update: (context, auth, previous) => previous!..updateUser(auth),
        ),
        ChangeNotifierProxyProvider<AuthProvider, NotificationProvider>(
          create: (context) => NotificationProvider(authProvider: null),
          update: (context, auth, previous) => previous!..updateUser(auth),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'ProSync',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: themeProvider.themeMode,
            debugShowCheckedModeBanner: false,
            home: const AuthGate(),
          );
        },
      ),
    );
  }
}
