import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import 'home_screen.dart';
import 'food_screen.dart';
import 'tdee_calculator.dart';
import 'body_fat_screen.dart';
import 'workout_screen.dart'; // ✅ الجديد
import 'profile_screen.dart';

// Main screen with bottom navigation between app pages

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int currentIndex = 0;
  late PageController _pageController;

  // Initialize page controller

  @override
  void initState() {
    _pageController = PageController();
    super.initState();
  }
  // Main layout with PageView and Bottom Navigation

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (i) => setState(() => currentIndex = i),
        children: [
          HomeScreen(pageController: _pageController), // ✅ واحدة بس
          const FoodScreen(),
          const TDEECalculatorScreen(),
          const BodyFatScreen(),
          const WorkoutScreen(),
          const ProfileScreen(),
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        color: AppColors.white,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _nav(Icons.home, 0),
            _nav(Icons.restaurant, 1),
            _nav(Icons.local_fire_department, 2),
            _nav(Icons.monitor_weight, 3),
            _nav(Icons.fitness_center, 4), // ✅ الجديد
            _nav(Icons.person, 5),
          ],
        ),
      ),
    );
  }

  // Navigation button for bottom bar

  Widget _nav(IconData icon, int index) {
    return IconButton(
      onPressed: () => _pageController.animateToPage(
        index,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ),
      icon: Icon(
        icon,
        color: currentIndex == index ? AppColors.primaryGreen : AppColors.grey,
      ),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}
