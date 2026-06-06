import 'package:flutter/material.dart';

import '../../app/theme/theme_controller.dart';

class ThemeModeButton extends StatelessWidget {
  const ThemeModeButton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = ThemeController.isDark(context);

    return IconButton(
      tooltip: isDark ? 'Use light theme' : 'Use dark theme',
      onPressed: () => ThemeController.toggle(context),
      icon: Icon(
        isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
      ),
    );
  }
}
