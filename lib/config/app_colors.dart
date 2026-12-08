import 'package:flutter/material.dart';

class AppColors {
  static const Color primary = Color(0xFF6C63FF);
  static const Color primaryColor = primary;
  static const Color secondary = Color(0xFF4FC3F7);

  static const Color success = Color(0xFF4CAF50);
  static const Color warning = Color(0xFFFFC107);
  static const Color danger = Color(0xFFE53935);

  static const Color background = Color(0xFFF7F8FC);

  static const Color card = Colors.white;

  static const Color cream = Color(0xFFFFF8E7);

  static const Color textDark = Color(0xFF222222);
  static const Color textLight = Color(0xFF757575);

  static const LinearGradient rainbowGradient = LinearGradient(
    colors: [
      Color(0xFF7B61FF),
      Color(0xFF42A5F5),
      Color(0xFF26C6DA),
      Color(0xFF66BB6A),
      Color(0xFFFFCA28),
      Color(0xFFFF7043),
      Color(0xFFEC407A),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Slightly bolder / more saturated version of the same rainbow,
  // used when dark mode is on. Just a touch deeper than normal —
  // enough to notice, not black.
  static const LinearGradient rainbowGradientBold = LinearGradient(
    colors: [
      Color(0xFF6A52DB),
      Color(0xFF3B8FD4),
      Color(0xFF22AEC0),
      Color(0xFF59A65D),
      Color(0xFFE0B020),
      Color(0xFFE0623A),
      Color(0xFFD0386C),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient blueGradient = LinearGradient(
    colors: [
      Color(0xFF6C63FF),
      Color(0xFF42A5F5),
    ],
  );

  static const LinearGradient greenGradient = LinearGradient(
    colors: [
      Color(0xFF43A047),
      Color(0xFF66BB6A),
    ],
  );

  static const LinearGradient orangeGradient = LinearGradient(
    colors: [
      Color(0xFFFF9800),
      Color(0xFFFF7043),
    ],
  );

  static const LinearGradient pinkGradient = LinearGradient(
    colors: [
      Color(0xFFE91E63),
      Color(0xFFAB47BC),
    ],
  );
}