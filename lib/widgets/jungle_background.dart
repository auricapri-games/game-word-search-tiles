import 'package:flutter/material.dart';

import '../ds/app_colors.dart';

/// Lush jungle gradient backdrop with a couple of decorative leaves.
/// Used as the root of every screen so the visual identity stays
/// consistent.
class JungleBackground extends StatelessWidget {
  const JungleBackground({
    required this.child,
    super.key,
    this.showLeaves = true,
  });

  final Widget child;
  final bool showLeaves;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: <Widget>[
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: <Color>[
                AppColors.backgroundAlt,
                AppColors.background,
                Color(0xFF021A11),
              ],
              stops: <double>[0.0, 0.55, 1.0],
            ),
          ),
        ),
        if (showLeaves) ...<Widget>[
          Positioned(
            top: -40,
            right: -50,
            child: _Leaf(size: 220, opacity: 0.18, rotation: 0.7),
          ),
          Positioned(
            bottom: -60,
            left: -60,
            child: _Leaf(size: 240, opacity: 0.16, rotation: -0.9),
          ),
        ],
        child,
      ],
    );
  }
}

class _Leaf extends StatelessWidget {
  const _Leaf({
    required this.size,
    required this.opacity,
    required this.rotation,
  });

  final double size;
  final double opacity;
  final double rotation;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: rotation,
      child: Opacity(
        opacity: opacity,
        child: Image.asset(
          'assets/sprites/leaf.png',
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder:
              (BuildContext _, Object __, StackTrace? ___) => const SizedBox(),
        ),
      ),
    );
  }
}
