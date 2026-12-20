import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/floating_nav_bar.dart';
import 'user_history_tab.dart';
import 'user_home_tab.dart';
import 'user_profile_tab.dart';

class UserShellScreen extends StatefulWidget {
  final int initialIndex;

  const UserShellScreen({super.key, this.initialIndex = 0});

  @override
  State<UserShellScreen> createState() => _UserShellScreenState();
}

class _UserShellScreenState extends State<UserShellScreen> {
  late int _selectedIndex;

  @override
  void initState() {
    super.initState();
    _selectedIndex = widget.initialIndex;
  }

  void _switchTab(int index) {
    setState(() => _selectedIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      UserHomeTab(onSwitchTab: _switchTab),
      const UserHistoryTab(),
      const UserProfileTab(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _selectedIndex,
        onTap: _switchTab,
        items: const [
          FloatingNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Beranda',
          ),
          FloatingNavItem(
            icon: Icons.history_rounded,
            activeIcon: Icons.history_rounded,
            label: 'Riwayat',
          ),
          FloatingNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
