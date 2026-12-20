import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class AdminUbahSandiScreen extends StatefulWidget {
  const AdminUbahSandiScreen({super.key});

  @override
  State<AdminUbahSandiScreen> createState() => _AdminUbahSandiScreenState();
}

class _AdminUbahSandiScreenState extends State<AdminUbahSandiScreen> {
  final _oldController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _ob1 = true;
  bool _ob2 = true;
  bool _ob3 = true;
  bool _isSaving = false;

  @override
  void dispose() {
    _oldController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _simpanPassword() async {
    final oldPass = _oldController.text;
    final newPass = _newController.text;
    final confirmPass = _confirmController.text;

    if (oldPass.isEmpty) {
      _showError('Kata sandi lama wajib diisi.');
      return;
    }
    if (newPass.length < 6) {
      _showError('Kata sandi baru minimal 6 karakter.');
      return;
    }
    if (newPass != confirmPass) {
      _showError('Konfirmasi kata sandi baru tidak cocok.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      await ProfileService.changePassword(
        passwordLama: oldPass,
        passwordBaru: newPass,
      );
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Kata sandi Admin berhasil diperbarui.')),
      );
      Navigator.pop(context);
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
      appBar: const MindSyncBackAppBar(title: 'Ubah Kata Sandi'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.secondaryFixed.withValues(alpha: 0.65),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: AppColors.primaryFixedDim.withValues(alpha: 0.5),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.verified_user_outlined,
                    color: AppColors.primary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Perbarui kata sandi akun Admin secara berkala untuk menjaga keamanan data pengguna.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.onPrimaryFixedVariant,
                      height: 1.4,
                    ),
                  ),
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
                  'Kata Sandi Saat Ini',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _oldController,
                  obscureText: _ob1,
                  decoration: InputDecoration(
                    hintText: 'Masukkan kata sandi lama',
                    fillColor: AppColors.background,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _ob1
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _ob1 = !_ob1),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Kata Sandi Baru',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _newController,
                  obscureText: _ob2,
                  decoration: InputDecoration(
                    hintText: 'Minimal 6 karakter',
                    fillColor: AppColors.background,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _ob2
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _ob2 = !_ob2),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Konfirmasi Kata Sandi Baru',
                  style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: _confirmController,
                  obscureText: _ob3,
                  decoration: InputDecoration(
                    hintText: 'Ulangi kata sandi baru',
                    fillColor: AppColors.background,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _ob3
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                      ),
                      onPressed: () => setState(() => _ob3 = !_ob3),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  '• Minimal 6 karakter\n• Disarankan kombinasi huruf dan angka',
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                    height: 1.6,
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
            label: _isSaving ? 'Menyimpan...' : 'Perbarui Kata Sandi',
            onPressed: _isSaving ? null : _simpanPassword,
          ),
        ),
      ),
    );
  }
}
