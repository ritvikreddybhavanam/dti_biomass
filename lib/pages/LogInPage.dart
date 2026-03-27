import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:dti_biomass/colors/AppColors.dart';
import 'package:dti_biomass/components/MyButton.dart';
import 'package:dti_biomass/components/TextField.dart';
import 'package:dti_biomass/pages/RegisterPage.dart';
import 'package:dti_biomass/pages/seller/SellerDashboard.dart';
import 'package:dti_biomass/services/auth_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'ForgotPasswordPage.dart';
import 'buyer/BuyerDashboard.dart';

class LogInPage extends StatefulWidget {
  const LogInPage({super.key});

  @override
  State<LogInPage> createState() => _LogInPageState();
}

class _LogInPageState extends State<LogInPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  // ---------------- LOGIN ----------------
  Future<void> signUserIn() async {
    final email = emailController.text.trim();
    final password = passwordController.text.trim();

    if (email.isEmpty || password.isEmpty) {
      showMessage("All fields are required");
      return;
    }

    String? result = await AuthService.signUserIn(email: email, password: password);

    if (result == null) {
      // success → fetch role from Firestore
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        final doc =
            await FirebaseFirestore.instance.collection("Users").doc(user.uid).get();
        final role = doc.data()?["role"];

        if (role == "Buyer") {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => BuyerDashboard()),
            (route) => false,
          );
        } else if (role == "Seller") {
          Navigator.pushAndRemoveUntil(
            context,
            MaterialPageRoute(builder: (_) => SellerDashboard()),
            (route) => false,
          );
        } else {
          showMessage("Unknown role. Contact support.");
        }
      }
    } else if (result.contains("Email not verified")) {
      showEmailVerificationDialog();
    } else {
      showMessage(result);
    }
  }

  // ---------------- UTILITIES ----------------
  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  void showEmailVerificationDialog() {
    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Email Not Verified"),
            content: const Text(
              "Your email is not verified.\n"
              "Please check your spam and verify before logging in.",
            ),
            actions: [
              TextButton(
                onPressed: () async {
                  await AuthService.sendVerificationEmail();
                  Navigator.pop(context);
                },
                child: const Text("Resend Email"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ---------------- UI ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(bottom: 25, top: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Don't have an account? ", style: GoogleFonts.inter(fontSize: 15)),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const RegisterPage()),
                );
              },
              child: Text(
                "Register Here",
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryBlue,
                ),
              ),
            ),
          ],
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 20),
                    Center(
                      child: Text(
                        'Log In',
                        style: GoogleFonts.inter(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: AppColors.ButtonName,
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                    MyTextField(hintText: 'Email', controller: emailController),
                    const SizedBox(height: 20),
                    MyTextField(
                      hintText: 'Password',
                      controller: passwordController,
                      obscureText: true,
                    ),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: GestureDetector(
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => ForgotPasswordPage()),
                          );
                        },
                        child: Text(
                          'Forgot Password?',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: AppColors.primaryBlue,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    MyButton(
                      BtnText: 'Log In',
                      onPressed: signUserIn,
                      BtnColor: AppColors.primaryBlue,
                    ),
                    const SizedBox(height: 60),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
