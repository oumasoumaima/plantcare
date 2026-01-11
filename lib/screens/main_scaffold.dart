import 'package:flutter/material.dart';
import '../utils/constants.dart';
import 'home/home_page.dart';
import 'plant/plant_library_page.dart';
import 'calendar/calendar_page.dart';
import 'settings/settings_page.dart';
import '../scanner/scanner_page.dart';

class MainScaffold extends StatefulWidget {
  const MainScaffold({super.key});

  @override
  State<MainScaffold> createState() => _MainScaffoldState();
}

class _MainScaffoldState extends State<MainScaffold> {
  int _currentIndex = 0;

  final List<Widget> _pages = [
    const HomePage(),
    const PlantLibraryPage(), // "Feuille"
    const ScannerPage(),      // "Camera"
    const CalendarPage(),     // "Calendrier"
    const SettingsPage(),     // "Profil"
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: const Color(0xFFE8F5E9), // Light green background for bar
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildNavItem(0, Icons.home_outlined, Icons.home),
                _buildNavItem(1, Icons.local_florist_outlined, Icons.local_florist),
                _buildNavItem(2, Icons.camera_alt_outlined, Icons.camera_alt),
                _buildNavItem(3, Icons.calendar_today_outlined, Icons.calendar_today),
                _buildNavItem(4, Icons.person_outline, Icons.person),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData outlineIcon, IconData filledIcon) {
    final isSelected = _currentIndex == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: isSelected
            ? BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              )
            : null,
        child: Icon(
          isSelected ? filledIcon : outlineIcon,
          color: isSelected ? AppColors.primary : AppColors.textLight,
          size: 28,
        ),
      ),
    );
  }
}
