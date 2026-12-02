import 'package:flutter/material.dart';

/// Adaptive delve. mark choosing `black.png` (dark) or `white.png` (light)
/// with rounded clipping so outer pixels blend smoothly into any surface.
class DelveLogo extends StatelessWidget {
  final double size;

  const DelveLogo({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final asset = isDark ? 'assets/logos/black.png' : 'assets/logos/white.png';

    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: Image.asset(
        asset,
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
