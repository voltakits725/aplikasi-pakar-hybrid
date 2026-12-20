import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/profile_service.dart';
import '../../services/skrining_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';
import 'user_notifications_screen.dart';
import 'user_result_detail_screen.dart';
import 'user_ruang_bantuan_screen.dart';
import 'user_screening_screen.dart';
import 'user_tips_tenang_screen.dart';

class UserHomeTab extends StatefulWidget {
  final ValueChanged<int> onSwitchTab;

  const UserHomeTab({super.key, required this.onSwitchTab});

  @override
  State<UserHomeTab> createState() => _UserHomeTabState();
}

class _UserHomeTabState extends State<UserHomeTab> {
  String _namaDepan = 'Kamu';
  Map<String, dynamic>? _latest;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  String _ambilNamaDepan(String? namaLengkap) {
    if (namaLengkap == null || namaLengkap.trim().isEmpty) return 'Kamu';
    return namaLengkap.trim().split(RegExp(r'\s+')).first;
  }

  Future<void> _loadData() async {
    final cached = await ApiService.getSavedUser();
    if (mounted && cached != null) {
      setState(() {
        _namaDepan = _ambilNamaDepan(cached['nama'] as String?);
      });
    }

    try {
      final profile = await ProfileService.getProfile();
      final riwayat = await SkriningService.getRiwayatSaya();
      if (!mounted) return;
      setState(() {
        _namaDepan = _ambilNamaDepan(profile['nama'] as String?);
        _latest = riwayat.isNotEmpty ? riwayat.first : null;
      });
    } catch (_) {
      // Tetap tampilkan data cache jika gagal refresh
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _bukaSkrining() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const UserScreeningScreen()),
    );
    _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
        children: [
          MindSyncBrandHeader(
            trailing: InkWell(
              borderRadius: BorderRadius.circular(24),
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const UserNotificationsScreen(),
                  ),
                );
              },
              child: Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  boxShadow: AppShadows.card,
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.notifications_none_rounded,
                      color: AppColors.textPrimary,
                      size: 22,
                    ),
                    Positioned(
                      top: 10,
                      right: 11,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: const BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Halo, $_namaDepan!',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Bagaimana perasaanmu hari ini?',
            style: TextStyle(
              fontSize: 14.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: MindSyncPrimaryButton(
                  label: 'Mulai Cek Stres',
                  icon: Icons.add_circle_outline_rounded,
                  onPressed: _bukaSkrining,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => widget.onSwitchTab(1),
                  icon: const Icon(Icons.history_rounded, size: 18),
                  label: const Text('Lihat Riwayat'),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primarySoft,
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          _buildLatestCard(),
          const SizedBox(height: 22),
          const Text(
            'Apa yang kamu butuhkan?',
            style: TextStyle(
              fontSize: 17,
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
            childAspectRatio: 1.05,
            children: [
              _buildActionTile(
                icon: Icons.sentiment_satisfied_alt_rounded,
                title: 'Cek Kondisi',
                subtitle: 'Kenali tingkat stresmu',
                onTap: _bukaSkrining,
              ),
              _buildActionTile(
                icon: Icons.insights_rounded,
                title: 'Riwayat Cek',
                subtitle: 'Pantau perkembangan',
                onTap: () => widget.onSwitchTab(1),
              ),
              _buildActionTile(
                icon: Icons.spa_outlined,
                title: 'Tips Tenang',
                subtitle: 'Saran & relaksasi',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UserTipsTenangScreen(),
                    ),
                  );
                },
              ),
              _buildActionTile(
                icon: Icons.support_agent_rounded,
                title: 'Ruang Bantuan',
                subtitle: 'Panduan & dukungan',
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const UserRuangBantuanScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLatestCard() {
    if (_isLoading && _latest == null) {
      return const MindSyncCard(
        padding: EdgeInsets.all(22),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (_latest == null) {
      return MindSyncCard(
        padding: const EdgeInsets.all(18),
        onTap: _bukaSkrining,
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: const BoxDecoration(
                color: AppColors.primarySoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.assignment_outlined,
                color: AppColors.primary,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Belum Ada Hasil Cek',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    'Yuk mulai cek kondisi pertamamu sekarang untuk melihat hasil analisis stres.',
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSecondary,
            ),
          ],
        ),
      );
    }

    final latest = _latest!;
    final kategori = (latest['kategori_stres'] as String?) ?? 'Normal';
    final katColor = AppColors.kategoriColor(kategori);
    final katBg = AppColors.kategoriBg(kategori);
    final skor = (latest['skor_sugeno'] as num).toDouble();
    final tanggal = SkriningService.formatTanggal(
      latest['created_at'] as String?,
    );
    final pemicu = (latest['pemicu_dominan'] as String?) ?? '-';

    return MindSyncCard(
      padding: const EdgeInsets.all(18),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => UserResultDetailScreen(resultData: latest),
          ),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Cek Terakhir • $tanggal',
                style: const TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
              MindSyncPillBadge(
                text: kategori == 'Normal' ? 'Normal' : 'Stres $kategori',
                textColor: katColor,
                bgColor: katBg,
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Skor Kondisi: ${skor.toStringAsFixed(2)} / 100',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const Icon(
                Icons.chevron_right_rounded,
                color: AppColors.textSecondary,
              ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: AppColors.surfaceContainer),
          ),
          Text(
            'Pemicu utama: $pemicu',
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return MindSyncCard(
      padding: const EdgeInsets.all(16),
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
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
              fontSize: 15.5,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            subtitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
