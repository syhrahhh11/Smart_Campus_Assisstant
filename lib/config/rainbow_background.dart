import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'theme_controller.dart';

/// Wraps [child] in a rainbow gradient background that automatically
/// switches between the normal and bold variant based on the global
/// dark mode toggle. Use this instead of a hardcoded
/// Container(decoration: BoxDecoration(gradient: AppColors.rainbowGradient))
/// so every screen stays in sync with the Settings dark mode switch.
class RainbowBackground extends StatelessWidget {
  final Widget child;

  const RainbowBackground({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: ThemeController.isDarkMode,
      builder: (context, isDark, _) {
        return Container(
          decoration: BoxDecoration(
            gradient: isDark
                ? AppColors.rainbowGradientBold
                : AppColors.rainbowGradient,
          ),
          child: child,
        );
      },
    );
  }
}