import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class AdminEditProfilScreen extends StatefulWidget {
  final Map<String, dynamic>? initialAdmin;

  const AdminEditProfilScreen({super.key, this.initialAdmin});

  @override
  State<AdminEditProfilScreen> createState() => _AdminEditProfilScreenState();
}

class _AdminEditProfilScreenState extends State<AdminEditProfilScreen> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _jabatanController = TextEditingController();
  final _divisiController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _isiForm(widget.initialAdmin);
    _muatProfil();
  }

  void _isiForm(Map<String, dynamic>? admin) {
    if (admin == null) return;
    _namaController.text = (admin['nama'] as String?) ?? '';
    _emailController.text = (admin['email'] as String?) ?? '';
    _jabatanController.text = (admin['jabatan'] as String?) ?? '';
    _divisiController.text = (admin['divisi'] as String?) ?? '';
  }

  Future<void> _muatProfil() async {
    final admin = widget.initialAdmin ?? await ApiService.getSavedUser();
    if (mounted && admin != null) {
      setState(() => _isiForm(admin));
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _emailController.dispose();
    _jabatanController.dispose();
    _divisiController.dispose();
    super.dispose();
  }

  Future<void> _simpanProfil() async {
    final nama = _namaController.text.trim();
    if (nama.length < 2) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Nama lengkap minimal 2 karakter.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ProfileService.updateProfile(
        nama: nama,
        jabatan: _jabatanController.text.trim(),
        divisi: _divisiController.text.trim(),
      );
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profil admin berhasil diperbarui.')),
      );
      Navigator.pop(context, true);
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final inisial = ProfileService.getInitials(
      _namaController.text.isEmpty ? 'AD' : _namaController.text,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MindSyncBackAppBar(title: 'Edit Profil'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 88,
                  height: 88,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: AppColors.primaryFixedDim,
                      width: 3,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      inisial,
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const MindSyncPillBadge(
                  text: 'Admin',
                  textColor: Colors.white,
                  bgColor: AppColors.primary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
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
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    hintText: 'Masukkan nama lengkap',
                    fillColor: AppColors.background,
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Email Admin',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    fillColor: AppColors.surfaceLow,
                    suffixIcon: Icon(
                      Icons.verified_user_outlined,
                      color: AppColors.primary,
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
                    hintText: 'Contoh: HR Manager',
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
                    hintText: 'Contoh: Human Resources',
                    fillColor: AppColors.background,
                  ),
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
                  label: _isSaving ? 'Menyimpan...' : 'Simpan Perubahan',
                  onPressed: _isSaving ? null : _simpanProfil,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
