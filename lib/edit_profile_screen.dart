import 'package:flutter/material.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF3285E1), Color(0xFF00D2A0)], // Same Gradient Theme
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- HEADER SECTION ---
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text(
                      "Edit Profile",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("Done", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  child: Column(
                    children: [
                      const SizedBox(height: 20),
                      // --- PROFILE PICTURE SECTION ---
                      const CircleAvatar(
                        radius: 60,
                        backgroundImage: AssetImage("assets/profile.jpg"), // Apnar asset path
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        "Md. AL NASIR UDDIN SIAM",
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        "Change Profile Picture",
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black),
                      ),

                      const SizedBox(height: 30),

                      // --- INPUT FIELDS ---
                      _buildInputField("First Name", "Denial"),
                      _buildInputField("Last Name", "Colompus"),
                      _buildInputField("Email", "example@gmail.com"),

                      // --- MOBILE NUMBER FIELD ---
                      const Align(
                        alignment: Alignment.centerLeft,
                        child: Text("Mobile Number", style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                      ),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 15),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                        ),
                        child: Row(
                          children: [
                            const Text("+88", style: TextStyle(fontSize: 16)),
                            const Icon(Icons.keyboard_arrow_down),
                            const SizedBox(width: 10),
                            const Expanded(
                              child: TextField(
                                decoration: InputDecoration(
                                  hintText: "01*********",
                                  border: InputBorder.none,
                                ),
                              ),
                            ),
                            const Icon(Icons.check, color: Color(0xFF00D2A0), size: 20),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Reusable Input Field Builder
  Widget _buildInputField(String label, String initialValue) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
        const SizedBox(height: 10),
        Container(
          margin: const EdgeInsets.only(bottom: 20),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(25),
          ),
          child: TextField(
            controller: TextEditingController(text: initialValue),
            decoration: const InputDecoration(
              border: InputBorder.none,
              suffixIcon: Icon(Icons.check, color: Color(0xFF00D2A0), size: 20),
            ),
          ),
        ),
      ],
    );
  }
}