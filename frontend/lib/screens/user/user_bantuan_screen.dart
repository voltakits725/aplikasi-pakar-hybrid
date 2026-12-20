import 'package:flutter/material.dart';
import '../../data/user_mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class UserBantuanScreen extends StatefulWidget {
  const UserBantuanScreen({super.key});

  @override
  State<UserBantuanScreen> createState() => _UserBantuanScreenState();
}

class _UserBantuanScreenState extends State<UserBantuanScreen> {
  String _query = '';
  int _expandedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final faqs = UserMockData.faqs.where((faq) {
      final q = _query.toLowerCase();
      return q.isEmpty ||
          faq['tanya']!.toLowerCase().contains(q) ||
          faq['jawab']!.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MindSyncBackAppBar(title: 'Bantuan & Panduan'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        children: [
          TextField(
            onChanged: (v) => setState(() => _query = v),
            decoration: const InputDecoration(
              hintText: 'Cari pertanyaan atau panduan...',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: AppColors.outline,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Pertanyaan yang Sering Diajukan',
            style: TextStyle(
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          ...List.generate(faqs.length, (index) {
            final faq = faqs[index];
            final expanded = _expandedIndex == index;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: MindSyncCard(
                padding: const EdgeInsets.all(16),
                onTap: () => setState(
                  () => _expandedIndex = expanded ? -1 : index,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            faq['tanya']!,
                            style: const TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                              height: 1.35,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Icon(
                          expanded
                              ? Icons.keyboard_arrow_up_rounded
                              : Icons.keyboard_arrow_down_rounded,
                          color: expanded
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ],
                    ),
                    if (expanded) ...[
                      const SizedBox(height: 10),
                      Text(
                        faq['jawab']!,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            );
          }),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: AppColors.secondaryFixed.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Masih butuh bantuan?',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: AppColors.onPrimaryFixed,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Tim kami siap membantu jika kamu mengalami kendala saat menggunakan aplikasi.',
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColors.onPrimaryFixedVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Menghubungi layanan bantuan MindSync.'),
                        ),
                      );
                    },
                    child: const Text('Hubungi Kami'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
