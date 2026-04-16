import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../services/storage_service.dart';
import 'login_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../lang/app_strings.dart';

// This screen displays user profile and settings (logout, delete account, language)

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String username = "";
  String email = "";
  Map<String, String>? currentUser;

  // Change app language and save preference

  Future<void> changeLanguage(String lang) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString("lang", lang);

    setState(() {
      AppStrings.setLanguage(lang);
    });
  }

  // Load user data when screen starts

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  // Fetch current logged-in user data

  void _loadUser() async {
    final user = await StorageService.loadCurrentUser();

    if (user != null) {
      setState(() {
        currentUser = user; // 🔥 مهم
        username = user["username"] ?? "";
        email = user["email"] ?? "";
      });
    }
  }

  // Logout user and navigate to login screen

  void _logout() async {
    await StorageService.logout();

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // Delete user account and all related data

  void _deleteAccount() async {
    if (currentUser == null) return;

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(AppStrings.get("delete_account")),
        content: Text(
          AppStrings.get("are_you_sure?_this_will_delete_all_your_data."),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(AppStrings.get("cancel")),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(AppStrings.get("delete")),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    await StorageService.deleteAccount(currentUser!["email"]!);

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  // Build profile UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(AppStrings.get("profile")),
        backgroundColor: AppColors.primaryGreen,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),

            const SizedBox(height: 10),

            Text(
              username,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            Text(email),

            const SizedBox(height: 30),

            ListTile(
              leading: const Icon(Icons.logout),
              title: Text(AppStrings.get("logout")),
              onTap: _logout,
            ),

            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: Text(AppStrings.get("delete")),
              onTap: _deleteAccount,
            ),

            ListTile(
              leading: const Icon(Icons.language),
              title: Text(AppStrings.get("language")),
              subtitle: Text(
                AppStrings.language == "ar" ? "العربية" : "English",
              ),
              trailing: const Icon(Icons.arrow_forward_ios, size: 16),
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  builder: (context) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        ListTile(
                          title: const Text("English"),
                          onTap: () async {
                            await changeLanguage("en");
                            Navigator.pop(context);
                          },
                        ),
                        ListTile(
                          title: const Text("العربية"),
                          onTap: () async {
                            await changeLanguage("ar");
                            Navigator.pop(context);
                          },
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
