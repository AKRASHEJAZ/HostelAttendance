import 'dart:async';

import 'package:flutter/material.dart';

import 'router.dart';

class AppSplashScreen extends StatefulWidget {
  const AppSplashScreen({super.key});

  @override
  State<AppSplashScreen> createState() => _AppSplashScreenState();
}

class _AppSplashScreenState extends State<AppSplashScreen> {
  bool _showContent = false;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    Future<void>.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) {
        return;
      }
      setState(() {
        _showContent = true;
      });
    });

    _navigationTimer = Timer(const Duration(milliseconds: 2200), () {
      if (!mounted) {
        return;
      }

      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          transitionDuration: const Duration(milliseconds: 500),
          pageBuilder: (context, animation, secondaryAnimation) =>
              const AppRouter(),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeOut,
              ),
              child: child,
            );
          },
        ),
      );
    });
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: isDark
                      ? [
                          const Color(0xFF0B0D10),
                          const Color(0xFF101217),
                          const Color(0xFF171A21),
                        ]
                      : [
                          const Color(0xFFF5F1E4),
                          const Color(0xFFE8E4D7),
                          const Color(0xFFDED9CB),
                        ],
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: CustomPaint(
                painter: _SplashGridPainter(
                  lineColor: colors.primary.withValues(alpha: isDark ? 0.18 : 0.12),
                ),
                child: const SizedBox(height: 320),
              ),
            ),
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: AnimatedSlide(
                offset: _showContent ? Offset.zero : const Offset(0, 0.08),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                child: AnimatedOpacity(
                  opacity: _showContent ? 1 : 0,
                  duration: const Duration(milliseconds: 700),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 112,
                        height: 112,
                        decoration: BoxDecoration(
                          color: theme.cardColor,
                          border: Border.all(color: colors.primary, width: 3),
                          boxShadow: [
                            BoxShadow(
                              color: isDark
                                  ? Colors.black
                                  : const Color(0xFF1B1B1B),
                              offset: isDark
                                  ? const Offset(10, 10)
                                  : const Offset(8, 8),
                              blurRadius: 0,
                            ),
                          ],
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              top: 12,
                              left: 12,
                              child: Container(
                                width: 18,
                                height: 18,
                                color: colors.secondary,
                              ),
                            ),
                            Positioned(
                              top: 12,
                              right: 12,
                              child: Container(
                                width: 24,
                                height: 6,
                                color: colors.primary,
                              ),
                            ),
                            Positioned(
                              bottom: 12,
                              left: 12,
                              child: Container(
                                width: 42,
                                height: 6,
                                color: colors.primary,
                              ),
                            ),
                            Center(
                              child: Text(
                                'HA',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: colors.primary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'HOSTEL ATTENDANCE',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.headlineMedium?.copyWith(
                          color: colors.primary,
                          letterSpacing: 1.8,
                        ),
                      ),
                      const SizedBox(height: 26),
                      Container(
                        width: 210,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: colors.primary,
                          border: Border.all(color: colors.primary, width: 2),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'INITIALIZING SYSTEM',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: theme.colorScheme.onPrimary,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: theme.colorScheme.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashGridPainter extends CustomPainter {
  const _SplashGridPainter({
    required this.lineColor,
  });

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;

    const spacing = 28.0;

    for (double x = 0; x <= size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    for (double y = 0; y <= size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SplashGridPainter oldDelegate) {
    return oldDelegate.lineColor != lineColor;
  }
}
