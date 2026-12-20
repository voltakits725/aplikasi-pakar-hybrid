import 'package:flutter/material.dart';
import '../../data/user_mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class UserTipsTenangScreen extends StatefulWidget {
  const UserTipsTenangScreen({super.key});

  @override
  State<UserTipsTenangScreen> createState() => _UserTipsTenangScreenState();
}

class _UserTipsTenangScreenState extends State<UserTipsTenangScreen> {
  String _selectedCategory = 'Semua';

  void _openBreathingDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text(
          'Latihan Napas 4-7-8',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            color: AppColors.primary,
          ),
        ),
        content: const Text(
          '1. Tarik napas perlahan lewat hidung selama 4 detik.\n'
          '2. Tahan napas selama 7 detik.\n'
          '3. Embuskan perlahan lewat mulut selama 8 detik.\n\n'
          'Ulangi 3 hingga 4 siklus untuk menurunkan ketegangan.',
          style: TextStyle(height: 1.5, fontSize: 13.5),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  void _openArticle(Map<String, String> article) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MindSyncPillBadge(
                text: article['kategori']!,
                textColor: AppColors.primary,
                bgColor: AppColors.primarySoft,
              ),
              const SizedBox(height: 12),
              Text(
                article['judul']!,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                article['isi']!,
                style: const TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Tutup'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String kategori) {
    switch (kategori) {
      case 'Tidur Nyenyak':
        return Icons.bedtime_outlined;
      case 'Pernapasan':
        return Icons.spa_outlined;
      default:
        return Icons.psychology_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = ['Semua', 'Pernapasan', 'Tidur Nyenyak', 'Kelola Pikiran'];
    final filtered = UserMockData.tipsArticles.where((item) {
      return _selectedCategory == 'Semua' ||
          item['kategori'] == _selectedCategory;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MindSyncBackAppBar(title: 'Tips Tenang'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
        children: [
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final cat = categories[index];
                final active = _selectedCategory == cat;
                return GestureDetector(
                  onTap: () => setState(() => _selectedCategory = cat),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: active ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: active
                            ? AppColors.primary
                            : AppColors.border.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Text(
                      cat,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.secondaryFixed.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.air_rounded,
                    color: AppColors.primary,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Latihan Napas 1 Menit',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onPrimaryFixed,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Tarik napas 4 detik, tahan sejenak, lalu embuskan perlahan untuk meredakan tegang.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: AppColors.onPrimaryFixedVariant,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: _openBreathingDialog,
                  icon: const Icon(Icons.play_arrow_outlined, size: 18),
                  label: const Text('Mulai Latihan'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Bacaan & Langkah Praktis',
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...filtered.map(
            (article) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: MindSyncCard(
                padding: const EdgeInsets.all(16),
                onTap: () => _openArticle(article),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primarySoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _iconFor(article['kategori']!),
                        color: AppColors.primary,
                        size: 23,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            article['kategori']!,
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            article['judul']!,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            article['durasi']!,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.outline,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
