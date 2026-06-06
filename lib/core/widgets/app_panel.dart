import 'package:flutter/material.dart';

class AppPanel extends StatelessWidget {
  const AppPanel({
    super.key,
    required this.child,
    this.padding,
    this.shadowOffset,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final Offset? shadowOffset;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final effectiveShadowOffset =
        shadowOffset ?? (isDark ? const Offset(8, 8) : const Offset(6, 6));

    return Padding(
      padding: EdgeInsets.only(
        top: 2,
        left: 2,
        right: effectiveShadowOffset.dx,
        bottom: effectiveShadowOffset.dy,
      ),
      child: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: isDark ? const Color(0xFF000000) : const Color(0xFF1B1B1B),
              offset: effectiveShadowOffset,
              blurRadius: 0,
            ),
          ],
        ),
        child: Card(
          clipBehavior: Clip.antiAlias,
          child: padding == null ? child : Padding(padding: padding!, child: child),
        ),
      ),
    );
  }
}
