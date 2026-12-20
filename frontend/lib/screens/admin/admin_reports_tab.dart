import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../services/api_service.dart';
import '../../services/skrining_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';
import 'admin_detail_laporan_screen.dart';

class AdminReportsTab extends StatefulWidget {
  const AdminReportsTab({super.key});

  @override
  State<AdminReportsTab> createState() => _AdminReportsTabState();
}

class _AdminReportsTabState extends State<AdminReportsTab> {
  String _selectedLevel = 'Semua';
  String _searchQuery = '';
  List<Map<String, dynamic>> _reports = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadReports();
  }

  Future<void> _loadReports() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await AdminService.getRiwayat();
      if (!mounted) return;
      setState(() => _reports = list);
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
    final levels = ['Semua', 'Berat', 'Sedang', 'Ringan', 'Normal'];

    final filtered = _reports.where((r) {
      final kat = (r['kategori_stres'] as String?) ?? 'Normal';
      final matchLevel = _selectedLevel == 'Semua' || kat == _selectedLevel;
      final q = _searchQuery.toLowerCase();
      final karyawan = Map<String, dynamic>.from(r['karyawan'] as Map);
      final nama = (karyawan['nama'] as String?) ?? '';
      final divisi = (karyawan['divisi'] as String?) ?? '';
      final pemicu = (r['pemicu_dominan'] as String?) ?? '';

      final matchSearch = q.isEmpty ||
          nama.toLowerCase().contains(q) ||
          divisi.toLowerCase().contains(q) ||
          pemicu.toLowerCase().contains(q);
      return matchLevel && matchSearch;
    }).toList();

    return RefreshIndicator(
      onRefresh: _loadReports,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        children: [
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: const InputDecoration(
              hintText: 'Cari nama karyawan, divisi, atau pemicu...',
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.outline),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: levels.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final lv = levels[index];
                final active = _selectedLevel == lv;
                final label = lv == 'Semua' ? 'Semua (${_reports.length})' : lv;
                return GestureDetector(
                  onTap: () => setState(() => _selectedLevel = lv),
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
                      label,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: active ? Colors.white : AppColors.textSecondary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_errorMessage != null)
            MindSyncCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.error),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: _loadReports,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            )
          else if (filtered.isEmpty)
            const MindSyncCard(
              padding: EdgeInsets.all(24),
              child: Text(
                'Belum ada laporan skrining yang cocok.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...filtered.map((report) {
              final karyawan = Map<String, dynamic>.from(
                report['karyawan'] as Map,
              );
              final nama = (karyawan['nama'] as String?) ?? '-';
              final divisi = (karyawan['divisi'] as String?)?.trim() ?? '';
              final kat = (report['kategori_stres'] as String?) ?? 'Normal';
              final skor = (report['skor_sugeno'] as num).toDouble();
              final cfTotal = (report['cf_total'] as num).toDouble();
              final pemicu = (report['pemicu_dominan'] as String?) ?? '-';
              final tanggal = SkriningService.formatTanggal(
                report['created_at'] as String?,
              );
              final waktu = SkriningService.formatWaktu(
                report['created_at'] as String?,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MindSyncCard(
                  padding: const EdgeInsets.all(16),
                  onTap: () async {
                    final deleted = await Navigator.push<bool>(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            AdminDetailLaporanScreen(report: report),
                      ),
                    );
                    if (deleted == true) {
                      _loadReports();
                    }
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              runSpacing: 6,
                              children: [
                                Text(
                                  nama,
                                  style: const TextStyle(
                                    fontSize: 15.5,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                MindSyncPillBadge(
                                  text: kat == 'Normal'
                                      ? 'Normal'
                                      : 'Stres $kat',
                                  textColor: AppColors.kategoriColor(kat),
                                  bgColor: AppColors.kategoriBg(kat),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              '$tanggal • $waktu • Z* ${skor.toStringAsFixed(1)} • CF ${cfTotal.toStringAsFixed(1)}%',
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    'Pemicu: $pemicu',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                ),
                                if (divisi.isNotEmpty) ...[
                                  const SizedBox(width: 8),
                                  MindSyncPillBadge(
                                    text: divisi,
                                    textColor: AppColors.primary,
                                    bgColor: AppColors.primarySoft,
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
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
}
