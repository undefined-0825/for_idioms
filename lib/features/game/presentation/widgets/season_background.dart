import 'package:flutter/material.dart';

class SeasonBackground extends StatelessWidget {
  const SeasonBackground({
    super.key,
    required this.child,
    this.assetPath = SeasonBackgroundAssets.haru,
  });

  final Widget child;
  final String assetPath;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          assetPath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              const ColoredBox(color: Color(0xFFF6F8FB)),
        ),
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xD9FFFFFF), Color(0xF2FFFFFF)],
            ),
          ),
        ),
        child,
      ],
    );
  }
}

abstract final class SeasonBackgroundAssets {
  static const haru = 'assets/images/backgrounds/seasons/haru.png';
  static const natu = 'assets/images/backgrounds/seasons/natu.png';
  static const aki = 'assets/images/backgrounds/seasons/aki.png';
  static const huyu = 'assets/images/backgrounds/seasons/huyu.png';

  static const values = [haru, natu, aki, huyu];
}
