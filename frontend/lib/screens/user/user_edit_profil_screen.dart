import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class UserEditProfilScreen extends StatefulWidget {
  final Map<String, dynamic>? initialUser;

  const UserEditProfilScreen({super.key, this.initialUser});

  @override
  State<UserEditProfilScreen> createState() => _UserEditProfilScreenState();
}

class _UserEditProfilScreenState extends State<UserEditProfilScreen> {
  final _namaController = TextEditingController();
  final _emailController = TextEditingController();
  final _jabatanController = TextEditingController();
  final _divisiController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _isiForm(widget.initialUser);
    _muatProfilTerbaru();
  }

  void _isiForm(Map<String, dynamic>? user) {
    if (user == null) return;
    _namaController.text = (user['nama'] as String?) ?? '';
    _emailController.text = (user['email'] as String?) ?? '';
    _jabatanController.text = (user['jabatan'] as String?) ?? '';
    _divisiController.text = (user['divisi'] as String?) ?? '';
  }

  Future<void> _muatProfilTerbaru() async {
    final user = widget.initialUser ?? await ApiService.getSavedUser();
    if (mounted && user != null) {
      setState(() => _isiForm(user));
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
        const SnackBar(content: Text('Perubahan profil berhasil disimpan.')),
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
      _namaController.text.isEmpty ? 'U' : _namaController.text,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MindSyncBackAppBar(title: 'Edit Profil'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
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
                  text: 'Karyawan',
                  textColor: AppColors.primary,
                  bgColor: AppColors.primarySoft,
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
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
                  'Email',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _emailController,
                  readOnly: true,
                  decoration: const InputDecoration(
                    fillColor: AppColors.surfaceLow,
                    suffixIcon: Icon(
                      Icons.verified_outlined,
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
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: MindSyncPrimaryButton(
            label: _isSaving ? 'Menyimpan...' : 'Simpan Perubahan',
            onPressed: _isSaving ? null : _simpanProfil,
          ),
        ),
      ),
    );
  }
}
