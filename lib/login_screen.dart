import 'package:flutter/material.dart';
import 'register_screen.dart';
import 'home_screen.dart';
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Toggle korar jonno variable
  bool isForgotPasswordMode = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 60),

              // Dynamic Title based on mode
              Text(
                isForgotPasswordMode ? "Reset Password" : "Login here",
                style: const TextStyle(
                  color: Color(0xFF1CB5D1),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                isForgotPasswordMode
                    ? "Enter your email to receive\na reset link"
                    : "Welcome back you’ve\nbeen missed!",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.black,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.2,
                ),
              ),

              const SizedBox(height: 50),

              // Email TextField (Shob shomoy thakbe)
              _buildTextField("Email"),

              // Password TextField (Shudhu Login mode-e thakbe)
              if (!isForgotPasswordMode) ...[
                const SizedBox(height: 20),
                _buildTextField("Password"),

                const SizedBox(height: 15),

                // Forgot Password Button
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      setState(() {
                        isForgotPasswordMode = true; // Mode change korbe
                      });
                    },
                    child: const Text(
                      "Forgot your password?",
                      style: TextStyle(
                        color: Color(0xFF1CB5D1),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 30),

              // Dynamic Main Button (Sign in vs Reset)
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const HomeScreen())
                    );
                    if (isForgotPasswordMode) {
                      // Reset logic ekhane hobe
                      print("Reset Link Sent!");
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1CB5D1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    elevation: 8,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: Text(
                    isForgotPasswordMode ? "Send Reset Link" : "Sign in",
                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Back to Login Button (Shudhu Forgot mode-e thakbe)
              if (isForgotPasswordMode)
                TextButton(
                  onPressed: () {
                    setState(() {
                      isForgotPasswordMode = false;
                    });
                  },
                  child: const Text(
                    "Back to Login",
                    style: TextStyle(
                      color: Colors.black54,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

              if (!isForgotPasswordMode) ...[
                // Create New Account Button
                TextButton(
                  onPressed: () {Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterScreen()));},
                  child: const Text(
                    "Create new account",
                    style: TextStyle(
                      color: Colors.black54,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),

                const SizedBox(height: 50),

                // Social Login Section
                const Text(
                  "Or continue with",
                  style: TextStyle(
                    color: Color(0xFF1CB5D1),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 20),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _socialIcon(Icons.g_mobiledata), // Example icons
                    const SizedBox(width: 20),
                    _socialIcon(Icons.facebook),
                    const SizedBox(width: 20),
                    _socialIcon(Icons.apple),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String hint) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4FF),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFF1CB5D1).withOpacity(0.2)),
      ),
      child: TextField(
        decoration: InputDecoration(
          hintText: hint,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          border: InputBorder.none,
        ),
      ),
    );
  }

  Widget _socialIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, size: 30, color: Colors.black),
    );
  }
}