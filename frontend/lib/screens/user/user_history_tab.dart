import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/skrining_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';
import 'user_result_detail_screen.dart';

class UserHistoryTab extends StatefulWidget {
  const UserHistoryTab({super.key});

  @override
  State<UserHistoryTab> createState() => _UserHistoryTabState();
}

class _UserHistoryTabState extends State<UserHistoryTab> {
  String _selectedFilter = 'Semua';
  List<Map<String, dynamic>> _riwayat = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadRiwayat();
  }

  Future<void> _loadRiwayat() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await SkriningService.getRiwayatSaya();
      if (!mounted) return;
      setState(() => _riwayat = list);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  void _showFilterSheet() {
    final options = ['Semua', 'Berat', 'Sedang', 'Ringan', 'Normal'];
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Filter Kategori Stres',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: options.map((opt) {
                  final active = _selectedFilter == opt;
                  return ChoiceChip(
                    label: Text(opt),
                    selected: active,
                    selectedColor: AppColors.primary,
                    labelStyle: TextStyle(
                      color: active ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) {
                      setState(() => _selectedFilter = opt);
                      Navigator.pop(context);
                    },
                  );
                }).toList(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final items = _riwayat.where((item) {
      return _selectedFilter == 'Semua' ||
          item['kategori_stres'] == _selectedFilter;
    }).toList();

    return RefreshIndicator(
      onRefresh: _loadRiwayat,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Riwayat Cek',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.4,
                ),
              ),
              IconButton(
                onPressed: _showFilterSheet,
                icon: const Icon(
                  Icons.filter_list_rounded,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            _selectedFilter == 'Semua'
                ? 'Ketuk salah satu riwayat untuk melihat detail hasilmu.'
                : 'Menampilkan kategori: $_selectedFilter',
            style: const TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 18),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.only(top: 48),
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
                    onPressed: _loadRiwayat,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            )
          else if (items.isEmpty)
            MindSyncCard(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const Icon(
                    Icons.history_rounded,
                    size: 40,
                    color: AppColors.outline,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _selectedFilter == 'Semua'
                        ? 'Belum ada riwayat cek kondisi.'
                        : 'Tidak ada riwayat dengan kategori $_selectedFilter.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            )
          else
            ...items.map((item) {
              final kategori = (item['kategori_stres'] as String?) ?? 'Normal';
              final dotColor = AppColors.kategoriColor(kategori);
              final label =
                  kategori == 'Normal' ? 'Normal' : 'Stres $kategori';
              final tanggal = SkriningService.formatTanggal(
                item['created_at'] as String?,
              );
              final waktu = SkriningService.formatWaktu(
                item['created_at'] as String?,
              );
              final skor = (item['skor_sugeno'] as num).toDouble();

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MindSyncCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 16,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            UserResultDetailScreen(resultData: item),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                    color: dotColor,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  label,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                MindSyncPillBadge(
                                  text: 'Skor ${skor.toStringAsFixed(1)}',
                                  textColor: dotColor,
                                  bgColor: AppColors.kategoriBg(kategori),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Padding(
                              padding: const EdgeInsets.only(left: 20),
                              child: Text(
                                '$tanggal • $waktu',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondary,
                                ),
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
              );
            }),
        ],
      ),
    );
  }
}
