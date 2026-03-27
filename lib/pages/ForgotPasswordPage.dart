import 'package:dti_biomass/colors/AppColors.dart';
import 'package:dti_biomass/components/MyButton.dart';
import 'package:dti_biomass/components/TextField.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final emailController = TextEditingController();

  @override
  void dispose() {
    emailController.dispose();
    super.dispose();
  }

  Future passwordReset() async {
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: emailController.text.trim(),
      );
      emailController.clear();
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(content: Text('Password reset link sent! Check your email'));
        },
      );
    } on FirebaseAuthException catch (e) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(content: Text(e.message.toString()));
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  icon: Icon(Icons.arrow_back),
                ),
              ),

              const SizedBox(height: 20),

              // Title
              Text(
                'Reset Password',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBlue,
                ),
              ),

              const SizedBox(height: 15),

              // Subtitle
              Text(
                'Enter your email and we will send you a link to reset your password.',
                style: GoogleFonts.inter(fontSize: 14, color: Colors.grey.shade900),
              ),

              const SizedBox(height: 30),

              // Email Input
              MyTextField(controller: emailController, hintText: 'Email'),

              const SizedBox(height: 25),

              // Button
              MyButton(
                BtnText: 'Reset Password',
                onPressed: passwordReset,
                BtnColor: AppColors.primaryBlue,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
