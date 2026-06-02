import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'admin_dashboard.dart';

class AdminLogin extends StatefulWidget {
  const AdminLogin({super.key});

  @override
  State<AdminLogin> createState() => _AdminLoginState();
}

class _AdminLoginState extends State<AdminLogin> {
  final TextEditingController _passController = TextEditingController();
  final String _adminPassword = "iworkedhardforit"; // 👈 Aap apna password yahan change kar sakti hain

  void _handleLogin() {
    if (_passController.text == _adminPassword) {
      Get.off(() => const AdminDashboard());
    } else {
      Get.snackbar(
        "Access Denied",
        "Wrong Password! Only DietBuddy admins allowed.",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F2027), // Splash screen se milta julta theme
      body: Center(
        child: Container(
          width: 400, // Web par login box chota aur pyara lagega
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.admin_panel_settings, size: 60, color: Colors.green),
              const SizedBox(height: 16),
              const Text(
                "DietBuddy Admin",
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _passController,
                obscureText: true, // Password ko dots mein dikhayega
                decoration: const InputDecoration(
                  labelText: "Enter Admin Password",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  onPressed: _handleLogin,
                  child: const Text("Login to Dashboard", style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}