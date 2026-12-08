import 'package:flutter/material.dart';

import '../../config/app_colors.dart';
import '../../config/rainbow_background.dart';

/// A Scaffold wrapper that gives every page the same look:
/// - rainbow background (soft normally, slightly bolder in dark mode)
/// - a synced header (AppBar) using the app's primary gradient
///
/// Use this instead of Scaffold(...) on any page so the whole app feels
/// consistent. Example:
///
/// GradientScaffold(
///   title: "Announcements",
///   body: ...,
///   floatingActionButton: ...,
/// )
class GradientScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;
  final Widget? drawer;
  final Widget? leading;
  final bool centerTitle;

  const GradientScaffold({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
    this.drawer,
    this.leading,
    this.centerTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: false,
      drawer: drawer,
      appBar: AppBar(
        elevation: 0,
        centerTitle: centerTitle,
        leading: leading,
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        actions: actions,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: AppColors.blueGradient,
          ),
        ),
      ),
      floatingActionButton: floatingActionButton,
      body: RainbowBackground(child: body),
    );
  }
}