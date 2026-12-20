import 'package:flutter/material.dart';
import '../../data/user_mock_data.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class UserNotificationsScreen extends StatefulWidget {
  const UserNotificationsScreen({super.key});

  @override
  State<UserNotificationsScreen> createState() =>
      _UserNotificationsScreenState();
}

class _UserNotificationsScreenState extends State<UserNotificationsScreen> {
  late List<Map<String, dynamic>> _items;

  @override
  void initState() {
    super.initState();
    _items = UserMockData.notifications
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

  IconData _iconFor(String tipe) {
    switch (tipe) {
      case 'tips':
        return Icons.favorite_border_rounded;
      case 'history':
        return Icons.assignment_turned_in_outlined;
      case 'security':
        return Icons.verified_user_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _iconBgFor(String tipe) {
    if (tipe == 'tips') return const Color(0xFFCCFBF1);
    return AppColors.primarySoft;
  }

  Color _iconColorFor(String tipe) {
    if (tipe == 'tips') return AppColors.tertiary;
    return AppColors.primary;
  }

  Widget _buildSection(String groupName) {
    final groupItems =
        _items.where((item) => item['group'] == groupName).toList();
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
        ...groupItems.map((item) {
          final unread = item['unread'] as bool;
          final tipe = item['tipe'] as String;
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: MindSyncCard(
              color: unread
                  ? AppColors.secondaryFixed.withValues(alpha: 0.45)
                  : AppColors.surface,
              borderColor: unread
                  ? AppColors.primaryFixedDim.withValues(alpha: 0.6)
                  : null,
              padding: const EdgeInsets.all(16),
              onTap: () => setState(() => item['unread'] = false),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: _iconBgFor(tipe),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _iconFor(tipe),
                      color: _iconColorFor(tipe),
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
                                decoration: const BoxDecoration(
                                  color: AppColors.primary,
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
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          _buildSection('Hari Ini'),
          const SizedBox(height: 8),
          _buildSection('Sebelumnya'),
        ],
      ),
    );
  }
}
