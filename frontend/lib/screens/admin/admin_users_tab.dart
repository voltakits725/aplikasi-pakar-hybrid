import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../services/api_service.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class AdminUsersTab extends StatefulWidget {
  final int refreshTick;

  const AdminUsersTab({super.key, this.refreshTick = 0});

  @override
  State<AdminUsersTab> createState() => _AdminUsersTabState();
}

class _AdminUsersTabState extends State<AdminUsersTab> {
  String _selectedRole = 'Semua';
  String _searchQuery = '';
  List<Map<String, dynamic>> _users = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadUsers();
  }

  @override
  void didUpdateWidget(covariant AdminUsersTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshTick != widget.refreshTick) {
      _loadUsers();
    }
  }

  Future<void> _loadUsers() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final list = await AdminService.getAllUsers();
      if (!mounted) return;
      setState(() => _users = list);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _resetPasswordDialog(Map<String, dynamic> user) async {
    final passController = TextEditingController();
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Reset Sandi: ${user['nama']}'),
        content: TextField(
          controller: passController,
          obscureText: true,
          decoration: const InputDecoration(
            labelText: 'Kata Sandi Baru (min 6 karakter)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    final newPass = passController.text;
    passController.dispose();

    if (confirm != true) return;
    if (newPass.length < 6) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kata sandi baru minimal 6 karakter.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    try {
      await AdminService.updateUser(user['id'] as int, {'password': newPass});
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Kata sandi ${user['nama']} berhasil direset.')),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
    }
  }

  Future<void> _hapusUserDialog(Map<String, dynamic> user) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Akun?'),
        content: Text(
          'Yakin ingin menghapus akun ${user['nama']} (${user['email']})? '
          'Semua riwayat skriningnya juga akan terhapus.',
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

    try {
      await AdminService.deleteUser(user['id'] as int);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Akun ${user['nama']} berhasil dihapus.')),
      );
      _loadUsers();
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final filters = ['Semua', 'Karyawan', 'Admin'];
    final filtered = _users.where((u) {
      final role = (u['role'] as String?) ?? 'karyawan';
      final matchRole = _selectedRole == 'Semua' ||
          (_selectedRole == 'Admin' && role == 'admin') ||
          (_selectedRole == 'Karyawan' && role == 'karyawan');
      final q = _searchQuery.toLowerCase();
      final matchSearch = q.isEmpty ||
          (u['nama'] as String).toLowerCase().contains(q) ||
          (u['email'] as String).toLowerCase().contains(q) ||
          ((u['divisi'] as String?) ?? '').toLowerCase().contains(q);
      return matchRole && matchSearch;
    }).toList();

    return RefreshIndicator(
      onRefresh: _loadUsers,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 96),
        children: [
          TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: const InputDecoration(
              hintText: 'Cari nama, email, atau divisi...',
              prefixIcon: Icon(Icons.search_rounded, color: AppColors.outline),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: filters.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final f = filters[index];
                final active = _selectedRole == f;
                final label = f == 'Semua' ? 'Semua (${_users.length})' : f;
                return GestureDetector(
                  onTap: () => setState(() => _selectedRole = f),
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
                        fontSize: 13,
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
                    onPressed: _loadUsers,
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            )
          else if (filtered.isEmpty)
            const MindSyncCard(
              padding: EdgeInsets.all(24),
              child: Text(
                'Tidak ada pengguna yang cocok.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          else
            ...filtered.map((user) {
              final nama = (user['nama'] as String?) ?? '-';
              final email = (user['email'] as String?) ?? '-';
              final isAdmin = user['role'] == 'admin';
              final divisi = (user['divisi'] as String?)?.trim() ?? '';
              final jabatan = (user['jabatan'] as String?)?.trim() ?? '';
              final infoKerja = [jabatan, divisi]
                  .where((s) => s.isNotEmpty)
                  .join(' • ');

              final terakhirRaw = user['skrining_terakhir'];
              final terakhir = terakhirRaw is Map
                  ? Map<String, dynamic>.from(terakhirRaw)
                  : null;
              final kat = terakhir != null
                  ? (terakhir['kategori_stres'] as String?)
                  : null;
              final totalCek = (user['total_skrining'] as num?)?.toInt() ?? 0;

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: MindSyncCard(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: isAdmin
                            ? AppColors.primary
                            : AppColors.primarySoft,
                        child: isAdmin
                            ? const Icon(
                                Icons.psychology_rounded,
                                color: Colors.white,
                                size: 22,
                              )
                            : Text(
                                ProfileService.getInitials(nama),
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 8,
                              children: [
                                Text(
                                  nama,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textPrimary,
                                  ),
                                ),
                                MindSyncPillBadge(
                                  text: isAdmin ? 'Admin' : 'Karyawan',
                                  textColor: isAdmin
                                      ? Colors.white
                                      : AppColors.onPrimaryFixedVariant,
                                  bgColor: isAdmin
                                      ? AppColors.primary
                                      : AppColors.primarySoft,
                                ),
                              ],
                            ),
                            const SizedBox(height: 3),
                            Text(
                              email,
                              style: const TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            if (infoKerja.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                infoKerja,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                if (!isAdmin && kat != null) ...[
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: AppColors.kategoriColor(kat),
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                ],
                                Expanded(
                                  child: Text(
                                    isAdmin
                                        ? 'Pengelola Sistem'
                                        : (kat != null
                                            ? 'Terakhir: ${kat == 'Normal' ? 'Normal' : 'Stres $kat'} ($totalCek cek)'
                                            : 'Belum pernah cek stres'),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        icon: const Icon(
                          Icons.more_vert_rounded,
                          color: AppColors.textSecondary,
                        ),
                        onSelected: (action) {
                          if (action == 'reset') {
                            _resetPasswordDialog(user);
                          } else if (action == 'hapus') {
                            _hapusUserDialog(user);
                          }
                        },
                        itemBuilder: (_) => const [
                          PopupMenuItem(
                            value: 'reset',
                            child: Text('Reset Kata Sandi'),
                          ),
                          PopupMenuItem(
                            value: 'hapus',
                            child: Text(
                              'Hapus Akun',
                              style: TextStyle(color: AppColors.error),
                            ),
                          ),
                        ],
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
