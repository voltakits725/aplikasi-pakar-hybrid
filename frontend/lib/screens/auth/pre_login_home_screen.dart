import 'package:flutter/material.dart';
import '../../data/user_mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/floating_nav_bar.dart';
import '../../widgets/mindsync_components.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class PreLoginHomeScreen extends StatefulWidget {
  const PreLoginHomeScreen({super.key});

  @override
  State<PreLoginHomeScreen> createState() => _PreLoginHomeScreenState();
}

class _PreLoginHomeScreenState extends State<PreLoginHomeScreen> {
  int _tabIndex = 0;

  void _openLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  void _openRegister() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RegisterScreen()),
    );
  }

  Widget _buildBerandaTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        MindSyncBrandHeader(
          trailing: FilledButton(
            onPressed: _openLogin,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              minimumSize: Size.zero,
            ),
            child: const Text('Masuk', style: TextStyle(fontSize: 13.5)),
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Hai, apa kabarmu hari ini?',
          style: TextStyle(
            fontSize: 27,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.5,
          ),
        ),
        const SizedBox(height: 8),
        const Text(
          'Yuk, luangkan waktu sejenak untuk mengenali kondisi pikiranmu.',
          style: TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.primary, AppColors.primaryContainer],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: AppShadows.primaryButton,
          ),
          child: Stack(
            children: [
              Positioned(
                top: -6,
                right: -6,
                child: Icon(
                  Icons.monitor_heart_outlined,
                  size: 72,
                  color: Colors.white.withValues(alpha: 0.14),
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Lagi Merasa Penat atau\nTertekan?',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Masuk atau daftar sekarang untuk mulai cek kondisi pikiranmu dan pantau perkembangannya kapan saja.',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.92),
                      fontSize: 13.5,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _openRegister,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: AppColors.primary,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(999),
                        ),
                      ),
                      child: const Text(
                        'Mulai Sekarang',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Center(
                    child: GestureDetector(
                      onTap: _openLogin,
                      child: Text(
                        'Sudah punya akun? Masuk di sini',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.95),
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Kenapa MindSync?',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 14),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 14,
          mainAxisSpacing: 14,
          childAspectRatio: 0.95,
          children: [
            _buildFeatureCard(
              Icons.assignment_turned_in_outlined,
              'Cek Cepat &\nMudah',
              'Cukup jawab pertanyaan singkat',
            ),
            _buildFeatureCard(
              Icons.psychology_outlined,
              'Analisis\nMendalam',
              'Kenali tingkat stres & pemicunya',
            ),
            _buildFeatureCard(
              Icons.shield_outlined,
              'Privasi Aman',
              'Cerita & jawabanmu tetap rahasia',
            ),
            _buildFeatureCard(
              Icons.support_agent_rounded,
              'Saran Personal',
              'Tips praktis sesuai kondisimu',
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFeatureCard(IconData icon, String title, String subtitle) {
    return MindSyncCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: const BoxDecoration(
              color: AppColors.primarySoft,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: AppColors.primary, size: 22),
          ),
          const SizedBox(height: 14),
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPanduanTab() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
      children: [
        MindSyncBrandHeader(
          trailing: FilledButton(
            onPressed: _openLogin,
            style: FilledButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              minimumSize: Size.zero,
            ),
            child: const Text('Masuk', style: TextStyle(fontSize: 13.5)),
          ),
        ),
        const SizedBox(height: 22),
        const Text(
          'Panduan MindSync',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Kenali bagaimana MindSync membantu memantau kondisi stres kerjamu.',
          style: TextStyle(fontSize: 13.5, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 18),
        ...UserMockData.faqs.map(
          (faq) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: MindSyncCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    faq['tanya']!,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    faq['jawab']!,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: _tabIndex == 0 ? _buildBerandaTab() : _buildPanduanTab(),
      ),
      bottomNavigationBar: FloatingNavBar(
        currentIndex: _tabIndex,
        onTap: (index) {
          if (index == 2) {
            _openLogin();
            return;
          }
          setState(() => _tabIndex = index);
        },
        items: const [
          FloatingNavItem(
            icon: Icons.home_outlined,
            activeIcon: Icons.home_rounded,
            label: 'Beranda',
          ),
          FloatingNavItem(
            icon: Icons.menu_book_outlined,
            activeIcon: Icons.menu_book_rounded,
            label: 'Panduan',
          ),
          FloatingNavItem(
            icon: Icons.person_outline_rounded,
            activeIcon: Icons.person_rounded,
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}
