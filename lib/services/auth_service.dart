import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============================
  // REGISTER USER
  // ============================
  static Future<String?> registerUser({
    required String email,
    required String password,
    required String confirmPassword,
    required String role,
  }) async {
    try {
      // Validation
      if ([email, password, confirmPassword, role].any((f) => f.isEmpty)) {
        return "All fields are required.";
      }

      if (password != confirmPassword) {
        return "Passwords do not match.";
      }

      // Register in Firebase
      UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;
      if (user == null) {
        return "Something went wrong. Try again.";
      }

      // Save user data in Firestore
      await _firestore.collection("Users").doc(user.uid).set({
        "email": email,
        "role": role,
        "uid": user.uid,
        "createdAt": Timestamp.now(),
      });

      // Send email verification
      await user.sendEmailVerification();

      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') return "Email already in use.";
      if (e.code == 'weak-password') return "Password should be at least 6 characters.";
      if (e.code == 'invalid-email') return "Enter a valid email.";
      return e.message ?? "Authentication error occurred.";
    } catch (e) {
      return "Error: $e";
    }
  }

  // ============================
  // LOGIN USER
  // ============================
  static Future<String?> signUserIn({
    required String email,
    required String password,
  }) async {
    try {
      if (email.isEmpty || password.isEmpty) {
        return "All fields are required.";
      }

      // Login
      UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      User? user = userCredential.user;
      if (user == null) {
        return "Login failed.";
      }

      // Check email verification
      if (!user.emailVerified) {
        return "Email not verified. Check inbox or spam.";
      }

      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return "No account found for this email.";
      if (e.code == 'wrong-password') return "Incorrect password.";
      return e.message ?? "Authentication error occurred.";
    } catch (e) {
      return "Error: $e";
    }
  }

  // ============================
  // GET USER ROLE
  // ============================
  static Future<String?> getUserRole() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final doc = await _firestore.collection("Users").doc(user.uid).get();
      return doc.data()?["role"];
    } catch (e) {
      return null;
    }
  }

  // ============================
  // SEND VERIFICATION EMAIL
  // ============================
  static Future<void> sendVerificationEmail() async {
    final user = _auth.currentUser;
    if (user != null && !user.emailVerified) {
      await user.sendEmailVerification();
    }
  }

  // ============================
  // LOGOUT
  // ============================
  static Future<void> signOut() async {
    await _auth.signOut();
  }

  // ============================
  // PASSWORD RESET
  // ============================
  static Future<String?> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null; // success
    } on FirebaseAuthException catch (e) {
      if (e.code == 'user-not-found') return "No account found for this email.";
      if (e.code == 'invalid-email') return "Enter a valid email.";
      return e.message ?? "Error occurred.";
    } catch (e) {
      return "Error: $e";
    }
  }
}
