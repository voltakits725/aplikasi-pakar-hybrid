import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/auth_service.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';
import '../auth/login_screen.dart';
import 'user_bantuan_screen.dart';
import 'user_edit_profil_screen.dart';
import 'user_pengingat_screen.dart';
import 'user_privasi_screen.dart';
import 'user_tentang_screen.dart';
import 'user_ubah_sandi_screen.dart';

class UserProfileTab extends StatefulWidget {
  const UserProfileTab({super.key});

  @override
  State<UserProfileTab> createState() => _UserProfileTabState();
}

class _UserProfileTabState extends State<UserProfileTab> {
  Map<String, dynamic>? _user;
  List<Map<String, dynamic>> _riwayat = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    // Tampilkan data cache dulu biar layar cepat terisi
    final cached = await ApiService.getSavedUser();
    if (mounted && cached != null) {
      setState(() => _user = cached);
    }

    try {
      final profile = await ProfileService.getProfile();
      final historyRaw = await ApiService.get('/api/v1/karyawan/skrining/riwayat');
      final historyList = (historyRaw as List)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();

      if (!mounted) return;
      setState(() {
        _user = profile;
        _riwayat = historyList;
      });
    } catch (_) {
      // Tetap tampilkan data terakhir jika gagal refresh
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _openEditProfil() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => UserEditProfilScreen(initialUser: _user),
      ),
    );
    if (updated == true) {
      _loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    final nama = (_user?['nama'] as String?) ?? 'Pengguna';
    final email = (_user?['email'] as String?) ?? '-';
    final jabatan = (_user?['jabatan'] as String?)?.trim() ?? '';
    final divisi = (_user?['divisi'] as String?)?.trim() ?? '';
    final infoKerja = [jabatan, divisi].where((s) => s.isNotEmpty).join(' • ');

    final latest = _riwayat.isNotEmpty ? _riwayat.first : null;
    final kategori = latest != null ? latest['kategori_stres'] as String : null;
    final skorBulat =
        latest != null ? (latest['skor_sugeno'] as num).round() : null;
    final durasiTidur =
        latest != null ? (latest['durasi_tidur'] as num).toDouble() : null;
    final jamKerja =
        latest != null ? (latest['jam_kerja'] as num).toDouble() : null;

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Profil',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              TextButton(
                onPressed: _openEditProfil,
                child: const Text(
                  'Edit Profil',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          MindSyncCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryFixedDim,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      ProfileService.getInitials(nama),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        email,
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (infoKerja.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        MindSyncPillBadge(
                          text: infoKerja,
                          textColor: AppColors.primary,
                          bgColor: AppColors.primarySoft,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Ringkasan Kondisimu',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          if (_isLoading && _user == null)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.5,
              children: [
                _buildSummaryTile(
                  title: 'Kondisi Terakhir',
                  value: kategori == null
                      ? 'Belum Ada'
                      : (kategori == 'Normal' ? 'Normal' : 'Stres $kategori'),
                  valueColor: kategori != null
                      ? AppColors.kategoriColor(kategori)
                      : AppColors.textSecondary,
                  subtitle: skorBulat != null
                      ? 'Skor $skorBulat / 100'
                      : 'Belum pernah cek',
                ),
                _buildSummaryTile(
                  title: 'Total Cek',
                  value: '${_riwayat.length} Kali',
                  valueColor: AppColors.primary,
                  subtitle: 'Riwayat tersimpan',
                ),
                _buildSummaryTile(
                  title: 'Durasi Tidur',
                  value: durasiTidur != null ? '$durasiTidur Jam' : '-',
                  valueColor: AppColors.primary,
                  trailingIcon: Icons.bedtime_outlined,
                ),
                _buildSummaryTile(
                  title: 'Jam Kerja',
                  value: jamKerja != null ? '$jamKerja Jam' : '-',
                  valueColor: AppColors.primary,
                  trailingIcon: Icons.schedule_rounded,
                ),
              ],
            ),
          const SizedBox(height: 20),
          MindSyncCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: [
                _buildMenuRow(
                  icon: Icons.lock_outline_rounded,
                  title: 'Ubah Kata Sandi',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UserUbahSandiScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64),
                _buildMenuRow(
                  icon: Icons.notifications_none_rounded,
                  title: 'Pengingat Cek Rutin',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UserPengingatScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64),
                _buildMenuRow(
                  icon: Icons.shield_outlined,
                  title: 'Privasi & Keamanan Data',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UserPrivasiScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64),
                _buildMenuRow(
                  icon: Icons.help_outline_rounded,
                  title: 'Bantuan & Panduan',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UserBantuanScreen(),
                      ),
                    );
                  },
                ),
                const Divider(height: 1, indent: 64),
                _buildMenuRow(
                  icon: Icons.info_outline_rounded,
                  title: 'Tentang MindSync',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const UserTentangScreen(),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton(
            onPressed: () async {
              await AuthService.logout();
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (_) => false,
              );
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.error,
              side: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            child: const Text(
              'Keluar',
              style: TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryTile({
    required String title,
    required String value,
    required Color valueColor,
    String? subtitle,
    IconData? trailingIcon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.secondaryFixed.withValues(alpha: 0.65),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (trailingIcon != null)
                Icon(trailingIcon, size: 17, color: AppColors.primary),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11.5,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildMenuRow({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      leading: Container(
        width: 38,
        height: 38,
        decoration: const BoxDecoration(
          color: AppColors.primarySoft,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: AppColors.primary, size: 20),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
        ),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.outline,
        size: 20,
      ),
      onTap: onTap,
    );
  }
}
