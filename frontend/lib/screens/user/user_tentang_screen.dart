import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class UserTentangScreen extends StatelessWidget {
  const UserTentangScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MindSyncBackAppBar(title: 'Tentang MindSync'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.monitor_heart_outlined,
                    size: 36,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'MindSync',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const MindSyncPillBadge(
                  text: 'Versi 1.0.0',
                  textColor: AppColors.textSecondary,
                  bgColor: AppColors.surfaceLow,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Teman Peduli Kesehatan Pikiranmu',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const MindSyncCard(
            padding: EdgeInsets.all(18),
            child: Text(
              'MindSync hadir untuk membantumu mengenali tingkat stres, memahami pemicunya, dan mengambil langkah kecil agar pikiran terasa lebih tenang setiap hari.',
              style: TextStyle(
                fontSize: 14,
                color: AppColors.textPrimary,
                height: 1.55,
              ),
            ),
          ),
          const SizedBox(height: 14),
          MindSyncCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _buildRow(context, Icons.description_outlined, 'Syarat & Ketentuan'),
                const Divider(height: 1, indent: 60),
                _buildRow(context, Icons.shield_outlined, 'Kebijakan Privasi'),
                const Divider(height: 1, indent: 60),
                _buildRow(context, Icons.star_border_rounded, 'Beri Penilaian Aplikasi'),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surfaceLow,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: AppColors.textSecondary,
                ),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Catatan: MindSync adalah alat bantu deteksi dini untuk mengenali kondisi stres dan bukan pengganti konsultasi dengan psikolog atau tenaga medis profesional.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRow(BuildContext context, IconData icon, String title) {
    return ListTile(
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: AppColors.primarySoft,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: AppColors.primary, size: 19),
      ),
      title: Text(
        title,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.outline,
        size: 20,
      ),
      onTap: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$title (tampilan pratinjau UI).')),
        );
      },
    );
  }
}
