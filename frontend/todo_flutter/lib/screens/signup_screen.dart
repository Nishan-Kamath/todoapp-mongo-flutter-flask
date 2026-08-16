import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import 'home_screen.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() =>
      _SignupScreenState();
}

class _SignupScreenState
    extends State<SignupScreen> {

  final nameController =
  TextEditingController();

  final emailController =
  TextEditingController();

  final passwordController =
  TextEditingController();

  final confirmPasswordController =
  TextEditingController();

  bool loading = false;

  Future<void> signup() async {

    final name =
    nameController.text.trim();

    final email =
    emailController.text.trim();

    final password =
        passwordController.text;

    final confirmPassword =
        confirmPasswordController.text;

    if (name.isEmpty ||
        email.isEmpty ||
        password.isEmpty ||
        confirmPassword.isEmpty) {

      showMessage(
        "Please fill all fields",
      );

      return;
    }

    if (password != confirmPassword) {

      showMessage(
        "Passwords do not match",
      );

      return;
    }

    if (password.length < 6) {

      showMessage(
        "Password must contain at least 6 characters",
      );

      return;
    }

    setState(() {
      loading = true;
    });

    try {

      await AuthService.signup(
        name,
        email,
        password,
      );

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const HomeScreen(),
        ),
            (route) => false,
      );

    } catch (e) {

      showMessage(
        e.toString().replaceFirst(
          "Exception: ",
          "",
        ),
      );

    } finally {

      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  void showMessage(String message) {

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }

  @override
  void dispose() {

    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Account"),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.stretch,

            children: [

              const SizedBox(height: 20),

              const Text(
                "Create your account",
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                "Start managing your tasks today.",
              ),

              const SizedBox(height: 30),

              TextField(
                controller: nameController,
                decoration:
                const InputDecoration(
                  labelText: "Full Name",
                  border: OutlineInputBorder(),
                  prefixIcon:
                  Icon(Icons.person_outline),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: emailController,
                keyboardType:
                TextInputType.emailAddress,
                decoration:
                const InputDecoration(
                  labelText: "Email",
                  border: OutlineInputBorder(),
                  prefixIcon:
                  Icon(Icons.email_outlined),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: passwordController,
                obscureText: true,
                decoration:
                const InputDecoration(
                  labelText: "Password",
                  border: OutlineInputBorder(),
                  prefixIcon:
                  Icon(Icons.lock_outline),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller:
                confirmPasswordController,
                obscureText: true,
                decoration:
                const InputDecoration(
                  labelText: "Confirm Password",
                  border: OutlineInputBorder(),
                  prefixIcon:
                  Icon(Icons.lock_outline),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 52,

                child: ElevatedButton(
                  onPressed:
                  loading ? null : signup,

                  child: loading
                      ? const SizedBox(
                    height: 24,
                    width: 24,
                    child:
                    CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                      : const Text(
                    "CREATE ACCOUNT",
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}