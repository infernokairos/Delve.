import 'package:flutter/material.dart';

/// delve. brand mark using the light logo (`white.png`) everywhere
/// with rounded clipping so outer pixels blend smoothly into any surface.
class DelveLogo extends StatelessWidget {
  final double size;

  const DelveLogo({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(size * 0.24),
      child: Image.asset(
        'assets/logos/white.png',
        width: size,
        height: size,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
      ),
    );
  }
}
