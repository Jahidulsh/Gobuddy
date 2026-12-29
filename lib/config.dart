// lib/config.dart

/// Addresses of the FastAPI backend (gobuddy_backend/app.py).
///
/// Android emulator: 10.0.2.2 points to your own computer.
/// Real phone: use your computer's Wi-Fi address, for example
/// http://192.168.0.10:5000 (phone and computer on the same network).
class AppConfig {
  static const String baseUrl = "http://10.0.2.2:5000";

  // The AI chat runs in the same backend, so it uses the same address.
  static const String chatBaseUrl = baseUrl;
}
