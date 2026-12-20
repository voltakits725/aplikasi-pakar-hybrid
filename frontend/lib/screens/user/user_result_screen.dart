import 'package:flutter/material.dart';
import '../../services/skrining_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';
import 'user_shell_screen.dart';

class UserResultScreen extends StatelessWidget {
  final Map<String, dynamic> resultData;

  const UserResultScreen({super.key, required this.resultData});

  String _ringkasanKategori(String kategori) {
    switch (kategori) {
      case 'Berat':
        return 'Pikiranmu sedang menanggung beban cukup berat. Yuk, beri ruang istirahat dan pertimbangkan berdiskusi dengan HRD atau profesional.';
      case 'Sedang':
        return 'Terdeteksi tekanan kerja tingkat sedang. Coba atur ulang prioritas dan jaga waktu istirahatmu.';
      case 'Ringan':
        return 'Ada sedikit tanda kelelahan ringan. Jeda singkat dan tidur cukup akan sangat membantu memulihkan energimu.';
      default:
        return 'Kondisi pikiranmu saat ini tergolong stabil dan sehat. Pertahankan ritme kerja dan istirahatmu ya!';
    }
  }

  @override
  Widget build(BuildContext context) {
    final kategori = (resultData['kategori_stres'] as String?) ?? 'Normal';
    final katColor = AppColors.kategoriColor(kategori);
    final katBg = AppColors.kategoriBg(kategori);
    final skorSugeno = (resultData['skor_sugeno'] as num).toDouble();
    final cfTotal = (resultData['cf_total'] as num).toDouble();
    final pemicu = (resultData['pemicu_dominan'] as String?) ?? '-';
    final detailCf = SkriningService.parseDetailCf(
      resultData['detail_cf_kategori'],
    );
    final rawSaran = resultData['saran_penanganan'];
    final tips = rawSaran is List
        ? rawSaran.map((e) => e.toString()).toList()
        : <String>[];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MindSyncBackAppBar(
        title: 'Hasil Cek Kondisi',
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 14),
            child: Center(
              child: MindSyncPillBadge(
                text: 'Tersimpan di Riwayat',
                textColor: AppColors.tertiary,
                bgColor: Color(0xFFDDF7F3),
                icon: Icons.check_circle_outline_rounded,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: katBg,
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'KONDISI PIKIRANMU SAAT INI',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                              letterSpacing: 0.4,
                              color: katColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            kategori == 'Normal'
                                ? 'Normal'
                                : 'Stres $kategori',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: katColor,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Skor Sugeno (Z*): ${skorSugeno.toStringAsFixed(2)} / 100',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: katColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 48,
                      height: 48,
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.self_improvement_rounded,
                        color: katColor,
                        size: 26,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  _ringkasanKategori(kategori),
                  style: TextStyle(
                    fontSize: 13.5,
                    color: katColor.withValues(alpha: 0.9),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryFixed.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Keyakinan (CF Total)',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onPrimaryFixedVariant,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '${cfTotal.toStringAsFixed(2)}%',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onPrimaryFixed,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.secondaryFixed.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Pemicu Utama',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.onPrimaryFixedVariant,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        pemicu,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.onPrimaryFixed,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          MindSyncCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Faktor yang Paling Memengaruhi',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 16),
                ...detailCf.entries.map((entry) {
                  final isDominant = entry.key == pemicu && entry.value > 0;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                entry.key,
                                style: const TextStyle(
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.w500,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '${entry.value.toStringAsFixed(2)}%',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: isDominant
                                    ? AppColors.error
                                    : AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: (entry.value / 100).clamp(0.0, 1.0),
                            minHeight: 8,
                            backgroundColor: AppColors.surfaceLow,
                            color: isDominant
                                ? AppColors.error
                                : (entry.value >= 40
                                    ? AppColors.primary
                                    : AppColors.secondaryContainer),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          if (tips.isNotEmpty) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: AppColors.secondaryFixed.withValues(alpha: 0.65),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: const BoxDecoration(
                          color: AppColors.primarySoft,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.lightbulb_outline_rounded,
                          color: AppColors.primary,
                          size: 19,
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Text(
                        'Saran untuk Kamu',
                        style: TextStyle(
                          fontSize: 15.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ...tips.map(
                    (tip) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '•  ',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              tip,
                              style: const TextStyle(
                                fontSize: 13.5,
                                color: AppColors.onPrimaryFixed,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          MindSyncPrimaryButton(
            label: 'Lihat di Riwayat',
            icon: Icons.history_rounded,
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(
                  builder: (_) => const UserShellScreen(initialIndex: 1),
                ),
                (_) => false,
              );
            },
          ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const UserShellScreen()),
                (_) => false,
              );
            },
            child: const Text(
              'Kembali ke Beranda',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
