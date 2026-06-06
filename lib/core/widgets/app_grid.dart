import 'package:flutter/material.dart';

class AppGrid extends StatelessWidget {
  const AppGrid({
    super.key,
    required this.children,
    this.minTileWidth = 120,
    this.spacing = 16,
    this.childAspectRatio = 1.05,
    this.shrinkWrap = true,
    this.physics = const NeverScrollableScrollPhysics(),
    this.maxCrossAxisCount = 2,
  });

  final List<Widget> children;
  final double minTileWidth;
  final double spacing;
  final double childAspectRatio;
  final bool shrinkWrap;
  final ScrollPhysics physics;
  final int maxCrossAxisCount;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final computedCount =
            ((width + spacing) / (minTileWidth + spacing)).floor();
        final crossAxisCount = computedCount.clamp(1, maxCrossAxisCount);

        return GridView.builder(
          shrinkWrap: shrinkWrap,
          physics: physics,
          itemCount: children.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: spacing,
            mainAxisSpacing: spacing,
            childAspectRatio: childAspectRatio,
          ),
          itemBuilder: (context, index) => children[index],
        );
      },
    );
  }
}
