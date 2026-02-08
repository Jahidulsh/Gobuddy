import 'package:flutter/material.dart';
import 'home_screen.dart';
class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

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
              const SizedBox(height: 50),

              // Title Section
              const Text(
                "Create Account",
                style: TextStyle(
                  color: Color(0xFF1CB5D1),
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),
              const Text(
                "Create an account so you can explore the best\nattractions, hotels, restaurants, and travel",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.black,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  height: 1.4,
                ),
              ),

              const SizedBox(height: 50),

              // TextFields
              _buildTextField("Email"),
              const SizedBox(height: 20),
              _buildTextField("Password"),
              const SizedBox(height: 20),
              _buildTextField("Confirm Password"),

              const SizedBox(height: 40),

              // Sign Up Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(builder: (context) => const HomeScreen())
                  );},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1CB5D1),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    elevation: 8,
                    shadowColor: const Color(0xFF1CB5D1).withValues(alpha: 0.3),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                  child: const Text(
                    "Sign up",
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // Back to Login
              TextButton(
                onPressed: () {
                  Navigator.pop(context); // Login page-e firat jabe
                },
                child: const Text(
                  "Already have an account",
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Social Section
              const Text(
                "Or continue with",
                style: TextStyle(color: Color(0xFF1CB5D1), fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 20),

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _socialIcon("assets/google_icon.png"),
                  const SizedBox(width: 20),
                  _socialIcon("assets/facebook_icon.png"),
                  const SizedBox(width: 20),
                  _socialIcon("assets/apple_icon.png"),
                ],
              ),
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
        border: Border.all(color: const Color(0xFF1CB5D1).withValues(alpha: 0.2)),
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

  Widget _socialIcon(String path) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F4FF),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Image.asset(path, width: 30, height: 30, errorBuilder: (c, e, s) => const Icon(Icons.person)),
    );
  }
}