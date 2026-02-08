import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Light background behind the card
      appBar: AppBar(
        backgroundColor: const Color(0xFF3285E1), // Blue header to match theme
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          // Top Blue Background Section
          Container(
            height: 150, // Height ektu bariyechi jate background chobi-ti bhalo bojha jay
            width: double.infinity,
            decoration: BoxDecoration(

              image: DecorationImage(
                image: const AssetImage("assets/header_bg.jpg"), // Apnar background image path
                fit: BoxFit.cover,
                opacity: 0.3, // Image-er upor blue tint rakhar jonno opacity koman thakbe
              ),
            ),
          ),

          SingleChildScrollView(
            child: Column(
              children: [
                // --- LOGO SECTION (Updated with Image) ---
                const SizedBox(height: 100),
                Center(
                  child: Image.asset(
                    "assets/logo2.png", // Apnar logo image-er path eikhane thakbe
                    height: 60,        // Design onujayi height adjust kora hoyeche
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) {
                      // Jodi chobi na pay, tobe eiti back-up hishabe purono text logo dekhabe
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("G", style: TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: Colors.black)),
                          const Icon(Icons.travel_explore, color: Color(0xFF00D2A0), size: 35),
                          const Text("Buddy", style: TextStyle(fontSize: 35, fontWeight: FontWeight.bold, color: Colors.black)),
                        ],
                      );
                    },
                  ),
                ),

                const SizedBox(height: 30),

                // --- MAIN WHITE CARD ---
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(30),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.05),
                        blurRadius: 15,
                        offset: const Offset(0, 5),
                      )
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Change Password",
                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 30),

                      // --- CURRENT PASSWORD FIELD ---
                      _buildPasswordField(
                        label: "Current Password",
                        icon: Icons.lock_outline,
                        isObscure: true,
                        showSuffix: false,
                      ),

                      // --- NEW PASSWORD FIELD ---
                      _buildPasswordField(
                        label: "New Password",
                        icon: Icons.lock_outline,
                        isObscure: !_isNewPasswordVisible,
                        showSuffix: true,
                        onSuffixTap: () {
                          setState(() => _isNewPasswordVisible = !_isNewPasswordVisible);
                        },
                      ),

                      // --- CONFIRM PASSWORD FIELD ---
                      _buildPasswordField(
                        label: "Confirm New Password",
                        icon: Icons.lock_outline,
                        isObscure: !_isConfirmPasswordVisible,
                        showSuffix: true,
                        onSuffixTap: () {
                          setState(() => _isConfirmPasswordVisible = !_isConfirmPasswordVisible);
                        },
                      ),

                      const SizedBox(height: 20),

                      // --- UPDATE BUTTON ---
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton(
                          onPressed: () {
                            // Add logic here
                            Navigator.pop(context);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF00D2A0), // Teal/Green color
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 0,
                          ),
                          child: const Text(
                            "Update Password",
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // --- REUSABLE INPUT FIELD BUILDER ---
  Widget _buildPasswordField({
    required String label,
    required IconData icon,
    required bool isObscure,
    bool showSuffix = false,
    VoidCallback? onSuffixTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.withOpacity(0.2)),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 5, spreadRadius: 1)
        ],
      ),
      child: TextField(
        obscureText: isObscure,
        decoration: InputDecoration(
          hintText: label,
          hintStyle: const TextStyle(color: Colors.grey),
          prefixIcon: Icon(icon, color: Colors.grey),
          suffixIcon: showSuffix
              ? IconButton(
            icon: Icon(isObscure ? Icons.toggle_off : Icons.toggle_on, color: Colors.grey, size: 30),
            onPressed: onSuffixTap,
          )
              : null,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
        ),
      ),
    );
  }
}