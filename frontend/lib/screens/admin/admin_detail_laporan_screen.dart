import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../services/api_service.dart';
import '../../services/profile_service.dart';
import '../../services/skrining_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class AdminDetailLaporanScreen extends StatefulWidget {
  final Map<String, dynamic> report;

  const AdminDetailLaporanScreen({super.key, required this.report});

  @override
  State<AdminDetailLaporanScreen> createState() =>
      _AdminDetailLaporanScreenState();
}

class _AdminDetailLaporanScreenState extends State<AdminDetailLaporanScreen> {
  List<Map<String, dynamic>> _detailJawaban = [];
  bool _isLoadingDetail = true;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _loadDetailJawaban();
  }

  Future<void> _loadDetailJawaban() async {
    final id = widget.report['id'] as int;
    try {
      final detail = await AdminService.getDetailRiwayat(id);
      final rawJawaban = detail['detail_jawaban'];
      if (mounted && rawJawaban is List) {
        setState(() {
          _detailJawaban = rawJawaban
              .map((e) => Map<String, dynamic>.from(e as Map))
              .toList();
        });
      }
    } catch (_) {
      // Tetap tampilkan ringkasan laporan meski detail jawaban gagal dimuat
    } finally {
      if (mounted) {
        setState(() => _isLoadingDetail = false);
      }
    }
  }

  Future<void> _hapusLaporan() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Laporan?'),
        content: const Text(
          'Yakin ingin menghapus riwayat skrining ini dari database?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => _isDeleting = true);
    try {
      await AdminService.deleteRiwayat(widget.report['id'] as int);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Riwayat skrining berhasil dihapus.')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) {
        setState(() => _isDeleting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final karyawan = Map<String, dynamic>.from(report['karyawan'] as Map);
    final nama = (karyawan['nama'] as String?) ?? '-';
    final email = (karyawan['email'] as String?) ?? '-';
    final jabatan = (karyawan['jabatan'] as String?)?.trim() ?? '';
    final divisi = (karyawan['divisi'] as String?)?.trim() ?? '';
    final infoKerja = [jabatan, divisi].where((s) => s.isNotEmpty).join(' • ');

    final kat = (report['kategori_stres'] as String?) ?? 'Normal';
    final katColor = AppColors.kategoriColor(kat);
    final katBg = AppColors.kategoriBg(kat);
    final skor = (report['skor_sugeno'] as num).toDouble();
    final cfTotal = (report['cf_total'] as num).toDouble();
    final pemicu = (report['pemicu_dominan'] as String?) ?? '-';
    final durasiTidur = (report['durasi_tidur'] as num).toDouble();
    final jamKerja = (report['jam_kerja'] as num).toDouble();
    final skorPhq = (report['skor_phq'] as num).toDouble();
    final skorPss10 = (report['skor_pss10'] as num).toDouble();
    final tanggal = SkriningService.formatTanggal(
      report['created_at'] as String?,
    );
    final waktu = SkriningService.formatWaktu(report['created_at'] as String?);
    final detailCf = SkriningService.parseDetailCf(
      report['detail_cf_kategori'],
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: MindSyncBackAppBar(
        title: 'Detail Laporan',
        actions: [
          IconButton(
            onPressed: _isDeleting ? null : _hapusLaporan,
            tooltip: 'Hapus Laporan',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: AppColors.error,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        children: [
          MindSyncCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: AppColors.primarySoft,
                  child: Text(
                    ProfileService.getInitials(nama),
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        nama,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '$email • $tanggal, $waktu',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (infoKerja.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          infoKerja,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: katBg,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: katColor.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TINGKAT STRES',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                        color: katColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      kat == 'Normal' ? 'Normal' : 'Stres $kat',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: katColor,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          skor.toStringAsFixed(2),
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: katColor,
                          ),
                        ),
                        Text(
                          ' / 100',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: katColor,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      'Skor Sugeno (Z*)',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: katColor.withValues(alpha: 0.85),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(15),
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
                      const SizedBox(height: 8),
                      Text(
                        '${cfTotal.toStringAsFixed(2)}%',
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(15),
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
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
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
                  'Ringkasan Variabel Input',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatChip('Skor PHQ', '${skorPhq.toInt()} / 30'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatChip('Skor PSS-10', '${skorPss10.toInt()} / 40'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _buildStatChip('Durasi Tidur', '$durasiTidur Jam'),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildStatChip('Jam Kerja', '$jamKerja Jam'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MindSyncCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Rincian Faktor Pemicu (CF)',
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 14),
                ...detailCf.entries.map((entry) {
                  final isHighest = entry.key == pemicu && entry.value > 0;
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
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            Text(
                              '${entry.value.toStringAsFixed(2)}%',
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: isHighest
                                    ? AppColors.error
                                    : (entry.value >= 40
                                        ? AppColors.primary
                                        : AppColors.textSecondary),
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
                            color: isHighest
                                ? AppColors.error
                                : (entry.value >= 40
                                    ? AppColors.primary
                                    : AppColors.outline),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 16),
          MindSyncCard(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            child: ExpansionTile(
              shape: const Border(),
              title: Text(
                'Rincian Jawaban (${_detailJawaban.length} item)',
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              subtitle: const Text(
                'Ketuk untuk melihat detail jawaban PHQ, PSS-10, & CF',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              children: _isLoadingDetail
                  ? const [
                      Padding(
                        padding: EdgeInsets.all(16),
                        child: CircularProgressIndicator(),
                      ),
                    ]
                  : _detailJawaban.map((item) {
                      final kode = (item['kode_item'] as String?) ?? '-';
                      final teks = (item['teks_item'] as String?) ?? '-';
                      final asli = (item['nilai_asli'] as num).toDouble();
                      final olah = (item['nilai_olah'] as num).toDouble();

                      return ListTile(
                        dense: true,
                        title: Text(
                          '$kode • $teks',
                          style: const TextStyle(fontSize: 12.5),
                        ),
                        trailing: Text(
                          asli == olah ? '$asli' : '$asli → $olah',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                          ),
                        ),
                      );
                    }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
