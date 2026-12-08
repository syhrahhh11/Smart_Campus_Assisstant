import 'package:flutter/material.dart';

import '../screens/auth/login_screen.dart';
import '../screens/auth/register_screen.dart';
import '../screens/auth/forgot_password_screen.dart';

import '../screens/student/student_dashboard.dart';
import '../screens/admin/admin_dashboard.dart';

class AppRoutes {
  static const String login = "/login";
  static const studentHome="/student";
  static const adminHome="/admin";
  static const String register = "/register";
  static const String forgotPassword = "/forgotPassword";

  static const String studentDashboard = "/studentDashboard";
  static const String adminDashboard = "/adminDashboard";

  static Map<String, WidgetBuilder> routes = {
    login: (context) => const LoginScreen(),
    register: (context) => const RegisterScreen(),
    forgotPassword: (context) => const ForgotPasswordScreen(),

    studentDashboard: (context) => const StudentDashboard(),
    adminDashboard: (context) => const AdminDashboard(),
  };
}