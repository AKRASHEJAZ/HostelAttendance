import 'package:flutter/material.dart';

import 'splash_screen.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';

class HostelAttendanceApp extends StatefulWidget {
  const HostelAttendanceApp({super.key});

  @override
  State<HostelAttendanceApp> createState() => _HostelAttendanceAppState();
}

class _HostelAttendanceAppState extends State<HostelAttendanceApp> {
  final ValueNotifier<ThemeMode> _themeMode = ValueNotifier(ThemeMode.light);

  @override
  void dispose() {
    _themeMode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeController(
      notifier: _themeMode,
      child: ValueListenableBuilder<ThemeMode>(
        valueListenable: _themeMode,
        builder: (context, themeMode, _) {
          return MaterialApp(
            title: 'Hostel Attendance',
            debugShowCheckedModeBanner: false,
            themeMode: themeMode,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            home: const AppSplashScreen(),
          );
        },
      ),
    );
  }
}
