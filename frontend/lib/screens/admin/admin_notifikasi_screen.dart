import 'package:flutter/material.dart';
import '../../data/admin_mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class AdminNotifikasiScreen extends StatefulWidget {
  const AdminNotifikasiScreen({super.key});

  @override
  State<AdminNotifikasiScreen> createState() => _AdminNotifikasiScreenState();
}

class _AdminNotifikasiScreenState extends State<AdminNotifikasiScreen> {
  String _selectedFilter = 'Semua';
  late List<Map<String, dynamic>> _items;

  @override
  void initState() {
    super.initState();
    _items = AdminMockData.notifications
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  void _markAllRead() {
    setState(() {
      for (final item in _items) {
        item['unread'] = false;
      }
    });
  }

  Widget _buildGroup(String groupName) {
    final list = _items.where((item) {
      final matchGroup = item['group'] == groupName;
      final matchFilter =
          _selectedFilter == 'Semua' || item['kategori'] == _selectedFilter;
      return matchGroup && matchFilter;
    }).toList();

    if (list.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            groupName,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        ...list.map((item) {
          final isAlert = item['isAlert'] as bool;
          final unread = item['unread'] as bool;
          final isExport = item['judul'].toString().contains('Ekspor');

          Color bg = AppColors.surface;
          Color? border;
          if (isAlert && unread) {
            bg = const Color(0xFFFFF0EE);
            border = AppColors.errorContainer;
          } else if (unread) {
            bg = AppColors.secondaryFixed.withValues(alpha: 0.45);
            border = AppColors.primaryFixedDim.withValues(alpha: 0.6);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: MindSyncCard(
              color: bg,
              borderColor: border,
              padding: const EdgeInsets.all(16),
              onTap: () => setState(() => item['unread'] = false),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: isAlert
                          ? AppColors.errorContainer
                          : (isExport
                              ? const Color(0xFFCCFBF1)
                              : AppColors.primarySoft),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isAlert
                          ? Icons.error_outline_rounded
                          : (isExport
                              ? Icons.check_circle_outline_rounded
                              : (item['judul'].toString().contains('Pengguna')
                                  ? Icons.person_add_alt_1_outlined
                                  : Icons.schedule_rounded)),
                      color: isAlert
                          ? AppColors.error
                          : (isExport
                              ? AppColors.tertiary
                              : AppColors.primary),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                item['judul'],
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                            ),
                            if (unread)
                              Container(
                                width: 9,
                                height: 9,
                                margin: const EdgeInsets.only(top: 5, left: 8),
                                decoration: BoxDecoration(
                                  color: isAlert
                                      ? AppColors.error
                                      : AppColors.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 5),
                        Text(
                          item['pesan'],
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item['waktu'],
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: AppColors.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['Semua', 'Stres Berat', 'Sistem'];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: MindSyncBackAppBar(
        title: 'Notifikasi',
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: const Text(
              'Tandai dibaca',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          SizedBox(
            height: 36,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = filters[index];
                final active = _selectedFilter == f;
                return GestureDetector(
                  onTap: () => setState(() => _selectedFilter = f),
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
                      f,
                      style: TextStyle(
                        fontSize: 12.5,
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
          _buildGroup('Hari Ini'),
          const SizedBox(height: 8),
          _buildGroup('Sebelumnya'),
        ],
      ),
    );
  }
}
