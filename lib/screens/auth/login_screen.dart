import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../config/app_colors.dart';
import 'register_screen.dart';
import 'forgot_password_screen.dart';
import '../student/student_dashboard.dart';
import '../../services/auth_service.dart';
import '../admin/admin_dashboard.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  final _formKey = GlobalKey<FormState>();

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool hidePassword = true;
  bool rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadRememberedEmail();
  }

  Future<void> _loadRememberedEmail() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString("remembered_email");
    if (savedEmail != null) {
      setState(() {
        emailController.text = savedEmail;
        rememberMe = true;
      });
    }
  }

  Future<void> _handleRememberMe() async {
    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString("remembered_email", emailController.text.trim());
    } else {
      await prefs.remove("remembered_email");
    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      body: Container(

        decoration: const BoxDecoration(
          gradient: AppColors.rainbowGradient,
        ),

        child: SafeArea(

          child: Center(

            child: SingleChildScrollView(

              padding: const EdgeInsets.all(20),

              child: Form(

                key: _formKey,

                child: Column(

                  children: [

                    Hero(
                      tag: "logo",
                      child: CircleAvatar(
                        radius: 55,
                        backgroundColor: Colors.white,
                        child: Icon(
                          Icons.school_rounded,
                          size: 60,
                          color: Colors.deepPurple,
                        ),
                      ),
                    ),

                    const SizedBox(height: 25),

                    const Text(
                      "CampusBloom",
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(height: 5),

                    const Text(
                      "Smart Campus Assistant",
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 17,
                      ),
                    ),

                    const SizedBox(height: 35),

                    Container(

                      padding: const EdgeInsets.all(25),

                      decoration: BoxDecoration(

                        color: Colors.white,

                        borderRadius: BorderRadius.circular(30),

                        boxShadow: [

                          BoxShadow(
                            color: Colors.black.withValues(alpha: .12),
                            blurRadius: 25,
                            offset: const Offset(0, 10),
                          )

                        ],

                      ),

                      child: Column(

                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          const Text(
                            "Welcome Back 👋",
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 8),

                          const Text(
                            "Login to continue your campus journey.",
                            style: TextStyle(
                              color: Colors.grey,
                            ),
                          ),

                          const SizedBox(height: 25),

                          TextFormField(
                            controller: emailController,

                            keyboardType:
                            TextInputType.emailAddress,

                            decoration: const InputDecoration(
                              labelText: "Email",
                              prefixIcon: Icon(Icons.email),
                            ),

                            validator: (value) {

                              if (value == null ||
                                  value.isEmpty) {

                                return "Please enter your email";

                              }

                              return null;

                            },
                          ),

                          const SizedBox(height: 18),

                          TextFormField(

                            controller: passwordController,

                            obscureText: hidePassword,

                            decoration: InputDecoration(

                              labelText: "Password",

                              prefixIcon:
                              const Icon(Icons.lock),

                              suffixIcon: IconButton(

                                icon: Icon(

                                  hidePassword

                                      ? Icons.visibility

                                      : Icons.visibility_off,

                                ),

                                onPressed: () {

                                  setState(() {

                                    hidePassword =
                                    !hidePassword;

                                  });

                                },

                              ),

                            ),

                            validator: (value) {

                              if (value == null ||
                                  value.isEmpty) {

                                return "Please enter your password";

                              }

                              return null;

                            },
                          ),

                          const SizedBox(height: 10),

                          Row(

                            children: [

                              Checkbox(

                                value: rememberMe,

                                onChanged: (value) {

                                  setState(() {

                                    rememberMe =
                                        value ?? false;

                                  });

                                },

                              ),

                              const Text("Remember Me"),

                              const Spacer(),

                              TextButton(

                                onPressed: () {

                                  Navigator.push(

                                    context,

                                    MaterialPageRoute(

                                      builder: (_) =>
                                      const ForgotPasswordScreen(),

                                    ),

                                  );

                                },

                                child: const Text(
                                  "Forgot Password?",
                                ),

                              )

                            ],

                          ),

                          const SizedBox(height: 20),

                          SizedBox(

                            width: double.infinity,

                            height: 55,

                            child: ElevatedButton(

                              onPressed: () async {

                                if (_formKey.currentState!.validate()) {

                                  final auth = AuthService();

                                  String? result = await auth.login(
                                    email: emailController.text,
                                    password: passwordController.text,
                                  );

                                  if (result == null) {

                                    await _handleRememberMe();

                                    String role = await auth.getRole();

                                    if (role == "admin") {

                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const AdminDashboard(),
                                        ),
                                      );

                                    } else {

                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => const StudentDashboard(),
                                        ),
                                      );

                                    }

                                  } else {

                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(result)),
                                    );

                                  }

                                }

                              },

                              child: const Text(
                                "LOGIN",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                  FontWeight.bold,
                                ),
                              ),

                            ),

                          ),

                          const SizedBox(height: 20),

                          Row(

                            mainAxisAlignment:
                            MainAxisAlignment.center,

                            children: [

                              const Text(
                                "Don't have an account?",
                              ),

                              TextButton(

                                onPressed: () {

                                  Navigator.push(

                                    context,

                                    MaterialPageRoute(

                                      builder: (_) =>
                                      const RegisterScreen(),

                                    ),

                                  );

                                },

                                child: const Text(
                                  "Register",
                                ),

                              )

                            ],

                          )

                        ],

                      ),

                    )

                  ],

                ),

              ),

            ),

          ),

        ),

      ),

    );

  }

}