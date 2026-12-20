import 'package:flutter/material.dart';
import '../../services/admin_service.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class AdminTambahPenggunaScreen extends StatefulWidget {
  const AdminTambahPenggunaScreen({super.key});

  @override
  State<AdminTambahPenggunaScreen> createState() =>
      _AdminTambahPenggunaScreenState();
}

class _AdminTambahPenggunaScreenState extends State<AdminTambahPenggunaScreen> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _sandiController = TextEditingController();
  final _jabatanController = TextEditingController();
  final _divisiController = TextEditingController();
  bool _obscure = true;
  bool _isSaving = false;
  String _role = 'karyawan';

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _sandiController.dispose();
    _jabatanController.dispose();
    _divisiController.dispose();
    super.dispose();
  }

  Future<void> _simpanAkun() async {
    final nama = _namaController.text.trim();
    final email = _emailController.text.trim();
    final sandi = _sandiController.text;

    if (nama.length < 2) {
      _showError('Nama lengkap minimal 2 karakter.');
      return;
    }
    if (email.isEmpty || !email.contains('@')) {
      _showError('Masukkan email yang valid.');
      return;
    }
    if (sandi.length < 6) {
      _showError('Kata sandi awal minimal 6 karakter.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await AdminService.createUser(
        nama: nama,
        email: email,
        password: sandi,
        jabatan: _jabatanController.text.trim(),
        divisi: _divisiController.text.trim(),
        role: _role,
      );
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Akun pengguna baru berhasil ditambahkan.')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      _showError(e.message);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: AppColors.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MindSyncBackAppBar(title: 'Tambah Pengguna'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          MindSyncCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Nama Lengkap',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _namaController,
                  decoration: const InputDecoration(
                    hintText: 'Masukkan nama lengkap',
                    fillColor: AppColors.background,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Email',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'contoh@perusahaan.co.id',
                    fillColor: AppColors.background,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Kata Sandi Awal',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _sandiController,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    hintText: 'Minimal 6 karakter',
                    fillColor: AppColors.background,
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Jabatan',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _jabatanController,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Staff Operasional',
                    fillColor: AppColors.background,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Divisi',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _divisiController,
                  decoration: const InputDecoration(
                    hintText: 'Contoh: Operasional',
                    fillColor: AppColors.background,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Peran Akun',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _buildRoleChip('karyawan', 'Karyawan'),
                    const SizedBox(width: 10),
                    _buildRoleChip('admin', 'Admin'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 14),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.surfaceContainer)),
          ),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _isSaving ? null : () => Navigator.pop(context),
                  child: const Text('Batal'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: MindSyncPrimaryButton(
                  label: _isSaving ? 'Menyimpan...' : 'Simpan Akun',
                  onPressed: _isSaving ? null : _simpanAkun,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoleChip(String value, String label) {
    final active = _role == value;
    return GestureDetector(
      onTap: () => setState(() => _role = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surfaceLow,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: active
                ? AppColors.primary
                : AppColors.border.withValues(alpha: 0.5),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
