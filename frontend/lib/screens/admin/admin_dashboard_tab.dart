import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../services/api_service.dart';
import '../../services/skrining_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';
import 'admin_detail_laporan_screen.dart';

class AdminDashboardTab extends StatefulWidget {
  final VoidCallback onViewAllReports;

  const AdminDashboardTab({super.key, required this.onViewAllReports});

  @override
  State<AdminDashboardTab> createState() => _AdminDashboardTabState();
}

class _AdminDashboardTabState extends State<AdminDashboardTab> {
  Map<String, dynamic>? _dashboard;
  List<Map<String, dynamic>> _latestReports = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final dashboard = await AdminService.getDashboard();
      final riwayat = await AdminService.getRiwayat();
      if (!mounted) return;
      setState(() {
        _dashboard = dashboard;
        _latestReports = riwayat.take(3).toList();
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading && _dashboard == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null && _dashboard == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: MindSyncCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _errorMessage!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.error),
                ),
                const SizedBox(height: 12),
                OutlinedButton(
                  onPressed: _loadData,
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final dash = _dashboard ?? {};
    final totalKaryawan = (dash['total_karyawan'] as num?)?.toInt() ?? 0;
    final totalSkrining = (dash['total_skrining'] as num?)?.toInt() ?? 0;
    final rataSugeno =
        (dash['rata_rata_skor_sugeno'] as num?)?.toDouble() ?? 0.0;
    final rataCf = (dash['rata_rata_cf_total'] as num?)?.toDouble() ?? 0.0;

    final distribusiRaw = dash['distribusi_kategori'] is Map
        ? Map<String, dynamic>.from(dash['distribusi_kategori'] as Map)
        : <String, dynamic>{};
    final jmlNormal = (distribusiRaw['Normal'] as num?)?.toInt() ?? 0;
    final jmlRingan = (distribusiRaw['Ringan'] as num?)?.toInt() ?? 0;
    final jmlSedang = (distribusiRaw['Sedang'] as num?)?.toInt() ?? 0;
    final jmlBerat = (distribusiRaw['Berat'] as num?)?.toInt() ?? 0;

    final pemicuRaw = dash['distribusi_pemicu_dominan'] is Map
        ? Map<String, dynamic>.from(dash['distribusi_pemicu_dominan'] as Map)
        : <String, dynamic>{};
    String pemicuTerbanyak = '-';
    int jumlahPemicuTerbanyak = 0;
    if (pemicuRaw.isNotEmpty) {
      final firstEntry = pemicuRaw.entries.first;
      pemicuTerbanyak = firstEntry.key;
      jumlahPemicuTerbanyak = (firstEntry.value as num).toInt();
    }

    final rekapDivisi = dash['rekap_per_divisi'] is List
        ? (dash['rekap_per_divisi'] as List)
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList()
        : <Map<String, dynamic>>[];

    int hitungPersen(int jumlah) {
      if (totalSkrining == 0) return 0;
      return ((jumlah / totalSkrining) * 100).round();
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Halo, Admin',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              SizedBox(height: 2),
              Text(
                'Pantau kondisi stres karyawan secara real-time',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
            children: [
              _buildKpiCard(
                icon: Icons.group_outlined,
                iconColor: AppColors.primary,
                bgColor: AppColors.secondaryFixed,
                label: 'Total Karyawan',
                value: '$totalKaryawan',
                valueColor: AppColors.onPrimaryFixed,
              ),
              _buildKpiCard(
                icon: Icons.assignment_turned_in_outlined,
                iconColor: AppColors.primary,
                bgColor: AppColors.secondaryFixed,
                label: 'Total Skrining',
                value: '$totalSkrining',
                valueColor: AppColors.onPrimaryFixed,
                subtitle: 'Rata CF: ${rataCf.toStringAsFixed(1)}%',
              ),
              _buildKpiCard(
                icon: Icons.warning_amber_rounded,
                iconColor: AppColors.error,
                bgColor: AppColors.errorContainer.withValues(alpha: 0.45),
                borderColor: AppColors.errorContainer,
                label: 'Stres Berat',
                labelColor: AppColors.onErrorContainer,
                value: '$jmlBerat',
                valueColor: AppColors.error,
                subtitle: 'Rata Z*: ${rataSugeno.toStringAsFixed(1)}',
                subtitleColor: AppColors.onErrorContainer,
              ),
              _buildKpiCard(
                icon: Icons.trending_up_rounded,
                iconColor: AppColors.primary,
                bgColor: AppColors.surface,
                borderColor: AppColors.border.withValues(alpha: 0.5),
                label: 'Pemicu Terbanyak',
                value: pemicuTerbanyak,
                valueColor: AppColors.textPrimary,
                valueFontSize: 14.5,
                subtitle: '$jumlahPemicuTerbanyak laporan',
              ),
            ],
          ),
          const SizedBox(height: 18),
          MindSyncCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Sebaran Tingkat Stres',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    MindSyncPillBadge(
                      text: '$totalSkrining data',
                      textColor: AppColors.primary,
                      bgColor: AppColors.secondaryFixed,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildDistributionBar(
                  'Normal ($jmlNormal)',
                  hitungPersen(jmlNormal),
                  AppColors.tertiary,
                ),
                _buildDistributionBar(
                  'Stres Ringan ($jmlRingan)',
                  hitungPersen(jmlRingan),
                  AppColors.primary,
                ),
                _buildDistributionBar(
                  'Stres Sedang ($jmlSedang)',
                  hitungPersen(jmlSedang),
                  AppColors.secondary,
                ),
                _buildDistributionBar(
                  'Stres Berat ($jmlBerat)',
                  hitungPersen(jmlBerat),
                  AppColors.error,
                ),
              ],
            ),
          ),
          if (rekapDivisi.isNotEmpty) ...[
            const SizedBox(height: 16),
            MindSyncCard(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Rekap per Divisi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...rekapDivisi.map((div) {
                    final namaDiv = (div['divisi'] as String?) ?? '-';
                    final totalDiv =
                        (div['total_skrining'] as num?)?.toInt() ?? 0;
                    final rataDiv =
                        (div['rata_rata_sugeno'] as num?)?.toDouble() ?? 0.0;
                    final beratDiv =
                        (div['jumlah_berat'] as num?)?.toInt() ?? 0;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  namaDiv,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                Text(
                                  '$totalDiv skrining • Rata Z*: ${rataDiv.toStringAsFixed(1)}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          MindSyncPillBadge(
                            text: 'Berat: $beratDiv',
                            textColor: beratDiv > 0
                                ? AppColors.error
                                : AppColors.tertiary,
                            bgColor: beratDiv > 0
                                ? AppColors.errorContainer.withValues(alpha: 0.45)
                                : const Color(0xFFDDF7F3),
                          ),
                        ],
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
          const SizedBox(height: 22),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Laporan Terbaru',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              GestureDetector(
                onTap: widget.onViewAllReports,
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_latestReports.isEmpty)
            const MindSyncCard(
              padding: EdgeInsets.all(20),
              child: Text(
                'Belum ada laporan skrining masuk.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ..._latestReports.map((report) {
              final karyawan = Map<String, dynamic>.from(
                report['karyawan'] as Map,
              );
              final nama = (karyawan['nama'] as String?) ?? '-';
              final divisi = (karyawan['divisi'] as String?)?.trim() ?? '';
              final kat = (report['kategori_stres'] as String?) ?? 'Normal';
              final skor = (report['skor_sugeno'] as num).toDouble();
              final tanggal = SkriningService.formatTanggal(
                report['created_at'] as String?,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: MindSyncCard(
                  padding: const EdgeInsets.all(15),
                  onTap: () async {
                    final deleted = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminDetailLaporanScreen(report: report),
                      ),
                    );
                    if (deleted == true) {
                      _loadData();
                    }
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              nama,
                              style: const TextStyle(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '$tanggal • Skor ${skor.toStringAsFixed(1)}',
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                MindSyncPillBadge(
                                  text: kat == 'Normal'
                                      ? 'Normal'
                                      : 'Stres $kat',
                                  textColor: AppColors.kategoriColor(kat),
                                  bgColor: AppColors.kategoriBg(kat),
                                ),
                                if (divisi.isNotEmpty)
                                  MindSyncPillBadge(
                                    text: divisi,
                                    textColor: AppColors.primary,
                                    bgColor: AppColors.primarySoft,
                                  ),
                              ],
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
              );
            }),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required IconData icon,
    required Color iconColor,
    required Color bgColor,
    Color? borderColor,
    required String label,
    Color? labelColor,
    required String value,
    required Color valueColor,
    double valueFontSize = 24,
    String? subtitle,
    Color? subtitleColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(18),
        border: borderColor != null ? Border.all(color: borderColor) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: labelColor ?? AppColors.onPrimaryFixedVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: valueFontSize,
                  fontWeight: FontWeight.w800,
                  color: valueColor,
                ),
              ),
              if (subtitle != null)
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: subtitleColor ?? AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDistributionBar(String label, int percent, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                '$percent%',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: (percent / 100).clamp(0.0, 1.0),
              minHeight: 8,
              backgroundColor: AppColors.surfaceLow,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
