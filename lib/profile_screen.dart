import 'package:flutter/material.dart';
import 'login_register_screen.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import 'settings_screen.dart';
import 'wallet_screen.dart';
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {

  // --- LOGOUT BOTTOM SHEET FUNCTION ---
  void _showLogoutBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(25.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Logout",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.black)),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  )
                ],
              ),
              const SizedBox(height: 15),
              const Text(
                "Your profile information will be saved to make things easier when you return. See you again!",
                textAlign: TextAlign.start,
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 25),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF44336), // Red color as per design
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () {
                    // --- FIXED NAVIGATION LOGIC ---
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const LoginRegisterScreen()),
                          (route) => false,
                    );
                    print("User logged out and redirected to Login/Register Screen");
                  },
                  child: const Text("Logout", style: TextStyle(color: Colors.white, fontSize: 18)),
                ),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF3285E1), Color(0xFF00D2A0)], // UI Theme
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header with Settings Icon
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.black),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Text("My Profile", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                    // Profile Screen er Header e nicher logic tuku add korun:
                    IconButton(
                      icon: const Icon(Icons.settings, color: Colors.black),
                      onPressed: () {
                        // Navigating to Settings Screen
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => const SettingsScreen()),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // Profile Image & Info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 25),
                child: Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Column(
                    children: [
                      const CircleAvatar(
                        radius: 50,
                        backgroundImage: AssetImage("assets/profile.jpg"), // Asset path check korun
                      ),
                      const SizedBox(height: 15),
                      const Text("Md. AL NASIR UDDIN SIAM",
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white)),
                      const Text("example@gmail.com", style: TextStyle(color: Colors.white70)),
                      const SizedBox(height: 15),
                      // Profile Screen er bhetor Edit Account button-e eita add korun:
                      OutlinedButton.icon(
                        onPressed: () {
                          Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => const EditProfileScreen())
                          );
                        },
                        icon: const Icon(Icons.edit, size: 16, color: Colors.white),
                        label: const Text("Edit Account", style: TextStyle(color: Colors.white)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Colors.white),
                          shape: const StadiumBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // --- UPDATED SETTINGS LIST ---
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: ListView(
                    children: [
                      _buildProfileItem(Icons.key, "Change Password", () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const ChangePasswordScreen())
                        );
                      }),
                      _buildProfileItem(Icons.favorite_border, "Favourites", () {
                        // Navigator.push(context, MaterialPageRoute(builder: (context) => const FavouritesScreen()));
                        print("Navigating to Favourites Screen");
                      }),
                      _buildProfileItem(Icons.star_border, "My Reviews", () {
                        // Navigator.push(context, MaterialPageRoute(builder: (context) => const ReviewsScreen()));
                        print("Navigating to My Reviews Screen");
                      }),
                      _buildProfileItem(Icons.wallet, "My Wallet", () {
                        Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const WalletScreen())
                        );
                      }),
                      _buildProfileItem(Icons.history, "History", () {
                        // Navigator.push(context, MaterialPageRoute(builder: (context) => const HistoryScreen()));
                        print("Navigating to History Screen");
                      }),
                    ],
                  ),
                ),
              ),

              // --- MAIN LOGOUT BUTTON ---
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    minimumSize: const Size(220, 50),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: () => _showLogoutBottomSheet(context),
                  child: const Text("Logout",
                      style: TextStyle(color: Color(0xFFF44336), fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --- UPDATED REUSABLE ITEM BUILDER ---
  Widget _buildProfileItem(IconData icon, String title, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: InkWell(
        onTap: onTap, // Protiti row ekhon click-able navigate button hishabe kaj korbe
        borderRadius: BorderRadius.circular(10),
        child: Row(
          children: [
            Icon(icon, color: Colors.orangeAccent, size: 24), // Profile Item Icon
            const SizedBox(width: 20),
            Text(
                title,
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Colors.black)
            ),
            const Spacer(),
            const Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: Color(0xFF3285E1) // Blue Arrow for navigation
            ),
          ],
        ),
      ),
    );
  }
}