import 'package:flutter/material.dart';
import '../services/storage_service.dart';
import 'main_screen.dart';
import '../constants/app_colors.dart';
import '../lang/app_strings.dart';

// Login & Register screen with local authentication

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  TextEditingController email = TextEditingController();
  TextEditingController password = TextEditingController();
  TextEditingController username = TextEditingController();

  bool isLogin = true;

  @override
  void initState() {
    super.initState();
    _autoLogin();
  }

  // Show error message using SnackBar

  void _showError(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  // ================= AUTO LOGIN =================
  // Automatically login if user session exists

  void _autoLogin() async {
    final user = await StorageService.loadCurrentUser();

    if (user != null) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const MainScreen()),
      );
    }
  }

  // ================= LOGIN =================
  // Handle user login

  void _login() async {
    if (email.text.trim().isEmpty) {
      return _showError(AppStrings.get("enter_email"));
    }

    if (password.text.trim().isEmpty) {
      return _showError(AppStrings.get("enter_password"));
    }

    final users = await StorageService.loadUsers();

    final user = users.firstWhere(
      (u) => u["email"] == email.text && u["password"] == password.text,
      orElse: () => {},
    );

    if (user.isEmpty) {
      return _showError(AppStrings.get("invalid_login"));
    }

    await StorageService.saveCurrentUser(user);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  // ================= REGISTER =================
  // Handle user registration

  void _register() async {
    if (username.text.trim().isEmpty) {
      return _showError(AppStrings.get("enter_username"));
    }

    if (email.text.trim().isEmpty) {
      return _showError(AppStrings.get("enter_email"));
    }

    if (password.text.trim().isEmpty) {
      return _showError(AppStrings.get("enter_password"));
    }

    final users = await StorageService.loadUsers();

    bool exists = users.any((u) => u["email"] == email.text);

    if (exists) {
      return _showError(AppStrings.get("email_exists"));
    }

    final newUser = {
      "email": email.text,
      "password": password.text,
      "username": username.text,
    };

    users.add(newUser);

    await StorageService.saveUsers(users);
    await StorageService.saveCurrentUser(newUser);

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainScreen()),
    );
  }

  // ================= UI =================
  // UI for login/register screen

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.lightGreen,
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(color: Colors.grey.shade200, blurRadius: 10),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Image.asset(
                    'assets/Transparent_logo_cropped.png',
                    width: 180,
                    height: 180,
                  ),

                  const SizedBox(height: 10),

                  Text(
                    AppStrings.get("fitness_tracker"),
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 20),

                  if (!isLogin)
                    TextField(
                      controller: username,
                      decoration: InputDecoration(
                        labelText: AppStrings.get("username"),
                      ),
                    ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: email,
                    decoration: InputDecoration(
                      labelText: AppStrings.get("email"),
                    ),
                  ),

                  const SizedBox(height: 10),

                  TextField(
                    controller: password,
                    obscureText: true,
                    decoration: InputDecoration(
                      labelText: AppStrings.get("password"),
                    ),
                  ),

                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryGreen,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      onPressed: isLogin ? _login : _register,
                      child: Text(
                        isLogin
                            ? AppStrings.get("login")
                            : AppStrings.get("register"),
                      ),
                    ),
                  ),

                  TextButton(
                    onPressed: () {
                      setState(() {
                        isLogin = !isLogin;
                      });
                    },
                    child: Text(
                      isLogin
                          ? AppStrings.get("dont_have_account")
                          : AppStrings.get("already_have_account"),
                      style: const TextStyle(color: AppColors.primaryGreen),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    username.dispose();
    super.dispose();
  }
}
