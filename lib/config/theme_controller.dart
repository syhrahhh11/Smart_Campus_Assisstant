import 'package:flutter/material.dart';

/// Simple app-wide dark mode toggle.
/// No external package needed — just a ValueNotifier that any
/// widget can listen to with a ValueListenableBuilder.
class ThemeController {
  static final ValueNotifier<bool> isDarkMode = ValueNotifier<bool>(false);

  static void toggle(bool value) {
    isDarkMode.value = value;
  }
}