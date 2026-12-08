import 'package:flutter/material.dart';

import '../../config/app_colors.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState
    extends State<ForgotPasswordScreen> {

  final emailController = TextEditingController();

  final formKey = GlobalKey<FormState>();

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

                key: formKey,

                child: Container(

                  padding: const EdgeInsets.all(25),

                  decoration: BoxDecoration(

                    color: Colors.white,

                    borderRadius: BorderRadius.circular(30),

                  ),

                  child: Column(

                    children: [

                      const Icon(
                        Icons.lock_reset,
                        size: 80,
                        color: Colors.deepPurple,
                      ),

                      const SizedBox(height: 20),

                      const Text(
                        "Forgot Password",
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 10),

                      const Text(
                        "Enter your email address to receive a password reset link.",
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 30),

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

                            return "Enter your email";

                          }

                          return null;

                        },

                      ),

                      const SizedBox(height: 30),

                      SizedBox(

                        width: double.infinity,

                        height: 55,

                        child: ElevatedButton(

                          onPressed: () {

                            if (formKey.currentState!
                                .validate()) {

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(

                                const SnackBar(

                                  content: Text(
                                    "Reset link will be sent after Firebase integration.",
                                  ),

                                ),

                              );

                            }

                          },

                          child: const Text(
                            "SEND RESET LINK",
                          ),

                        ),

                      ),

                      const SizedBox(height: 15),

                      TextButton(

                        onPressed: () {

                          Navigator.pop(context);

                        },

                        child: const Text(
                          "Back to Login",
                        ),

                      )

                    ],

                  ),

                ),

              ),

            ),

          ),

        ),

      ),

    );

  }

}