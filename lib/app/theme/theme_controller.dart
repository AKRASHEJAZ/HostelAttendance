import 'package:flutter/material.dart';

class ThemeController extends InheritedNotifier<ValueNotifier<ThemeMode>> {
  const ThemeController({
    super.key,
    required ValueNotifier<ThemeMode> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ValueNotifier<ThemeMode> notifierOf(BuildContext context) {
    final controller =
        context.dependOnInheritedWidgetOfExactType<ThemeController>();
    assert(controller != null, 'ThemeController not found in widget tree.');
    return controller!.notifier!;
  }

  static ThemeMode modeOf(BuildContext context) {
    return notifierOf(context).value;
  }

  static bool isDark(BuildContext context) {
    return modeOf(context) == ThemeMode.dark;
  }

  static void toggle(BuildContext context) {
    final notifier = notifierOf(context);
    notifier.value =
        notifier.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }
}
