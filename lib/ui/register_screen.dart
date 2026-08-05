import 'package:flutter/material.dart';
import 'package:minimal_messenger/DI/service_locator.dart';
import 'package:minimal_messenger/services/auth/auth_service.dart';
import 'package:minimal_messenger/widgets/my_button.dart';
import 'package:minimal_messenger/widgets/my_textfield.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key, required this.callBack});
  final VoidCallback callBack;

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final user = AuthServices(locator.get(), locator.get());
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController pwConfirmController = TextEditingController();

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    pwConfirmController.dispose();
    super.dispose();
  }

  Future<void> signUp(String name, String email, String password, String passwordConfirm) async {
    if (password == passwordConfirm) {
      try {
        showDialog(
          context: context,
          builder: (context) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          },
        );
        await user.signUp(name, email, password);
        if (!mounted) return;
        Navigator.pop(context);
      } on Exception catch (ex) {
        showDialog(
          context: context,
          builder: (context) {
            return AlertDialog(
              content: Text(ex.toString()),
            );
          },
        );
      }
    } else {
      showDialog(
        context: context,
        builder: (context) {
          return const AlertDialog(
            content: Text("Passwords dont' match"),
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.12),
                  ),
                  child: Icon(
                    Icons.message_rounded,
                    color: Theme.of(context).colorScheme.primary,
                    size: 56,
                  ),
                ),
                const SizedBox(height: 28),
                Text(
                  "Create your messenger account",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: Theme.of(context).colorScheme.inversePrimary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  "Add your name now and complete your profile later.",
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                MyTextField(
                  hint: "Name",
                  obsecure: false,
                  controller: nameController,
                ),
                const SizedBox(height: 12),
                MyTextField(
                  hint: "Email",
                  obsecure: false,
                  controller: emailController,
                ),
                const SizedBox(height: 12),
                MyTextField(
                  hint: "Password",
                  obsecure: true,
                  controller: passwordController,
                ),
                const SizedBox(height: 12),
                MyTextField(
                  hint: "Confirm Password",
                  obsecure: true,
                  controller: pwConfirmController,
                ),
                const SizedBox(height: 24),
                MyButton(
                  text: "Register",
                  onTap: () async {
                    await signUp(
                      nameController.text.trim(),
                      emailController.text.trim(),
                      passwordController.text.trim(),
                      pwConfirmController.text.trim(),
                    );
                  },
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "Already have an account? ",
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    GestureDetector(
                      onTap: widget.callBack,
                      child: Text(
                        "Login now",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.inversePrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
