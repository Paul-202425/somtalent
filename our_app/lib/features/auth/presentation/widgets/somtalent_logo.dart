import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';

/// Green globe mark + wordmark, matching the "GlobalPath"-branded prototype
/// header re-skinned as SomTalent.
class SomTalentLogo extends StatelessWidget {
  const SomTalentLogo({this.size = 28, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: const BoxDecoration(
            color: AppColors.primaryGreen,
            shape: BoxShape.circle,
          ),
          child: Icon(Icons.public, color: Colors.white, size: size * 0.62),
        ),
        SizedBox(width: size * 0.32),
        Text(
          'SomTalent',
          style: TextStyle(
            fontSize: size * 0.64,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).colorScheme.onSurface,
          ),
        ),
      ],
    );
  }
}

/// Small decorative flag-inspired shapes used behind headlines on the
/// welcome/success screens (green + red parallelograms, per the prototype).
class FlagAccentShapes extends StatelessWidget {
  const FlagAccentShapes({super.key});

  @override
  Widget build(BuildContext context) {
    Widget shape(Color color) => Transform.rotate(
      angle: -0.15,
      child: Container(
        width: 34,
        height: 20,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(4),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        shape(AppColors.primaryGreenLight),
        const SizedBox(width: 10),
        shape(AppColors.accentRed),
      ],
    );
  }
}
