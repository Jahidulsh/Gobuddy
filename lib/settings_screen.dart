import 'package:flutter/material.dart';
import 'main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isNotificationEnabled = true;

  @override
  Widget build(BuildContext context) {
    // Current theme check korar jonno
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final iconColor = isDark ? Colors.white70 : Colors.black87;
    final textColor = isDark ? Colors.white : Colors.black;

    return Scaffold(
      appBar: AppBar(
        title: Text(
            "Settings",
            style: TextStyle(color: textColor, fontWeight: FontWeight.bold)
        ),
        backgroundColor: Colors.transparent, // Background auto theme onujayi hobe
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: textColor),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          _buildSectionHeader("Account Settings"),
          _buildSettingItem(Icons.person_outline, "Account Information", () {}, iconColor, textColor),
          _buildSettingItem(Icons.language, "Language", () {}, iconColor, textColor, trailingText: "English"),

          const Divider(height: 40),
          _buildSectionHeader("Preferences"),

          // Dark Mode Toggle
          _buildToggleItem(
            Icons.dark_mode_outlined,
            "Dark Mode",
            isDark,
                (val) {
              MyApp.of(context).changeTheme(
                val ? ThemeMode.dark : ThemeMode.light,
              );
            },
            iconColor,
            textColor,
          ),

          // Notification Toggle
          _buildToggleItem(
            Icons.notifications_none,
            "Push Notifications",
            _isNotificationEnabled,
                (val) {
              setState(() => _isNotificationEnabled = val);
            },
            iconColor,
            textColor,
          ),

          const Divider(height: 40),
          _buildSectionHeader("Privacy & Support"),
          _buildSettingItem(Icons.lock_outline, "Privacy Policy", () {}, iconColor, textColor),
          _buildSettingItem(Icons.help_outline, "Help Center", () {}, iconColor, textColor),
          _buildSettingItem(Icons.info_outline, "About App", () {}, iconColor, textColor),

          const SizedBox(height: 40),
          TextButton(
            onPressed: () {},
            child: const Text("Delete Account", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // --- UI Helpers ---
  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
          title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1CB5D1))
      ),
    );
  }

  Widget _buildSettingItem(
      IconData icon, String title, VoidCallback onTap, Color iconCol, Color textCol, {String? trailingText}) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: iconCol), // Auto icon color change
      title: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: textCol)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (trailingText != null)
            Text(trailingText, style: TextStyle(color: textCol.withOpacity(0.6))),
          Icon(Icons.arrow_forward_ios, size: 16, color: iconCol.withOpacity(0.5)),
        ],
      ),
      onTap: onTap,
    );
  }

  Widget _buildToggleItem(
      IconData icon, String title, bool value, Function(bool) onChanged, Color iconCol, Color textCol) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, color: iconCol), // Auto icon color change
      title: Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: textCol)),
      trailing: Switch(
        value: value,
        activeColor: const Color(0xFF00D2A0),
        onChanged: onChanged,
      ),
    );
  }
}