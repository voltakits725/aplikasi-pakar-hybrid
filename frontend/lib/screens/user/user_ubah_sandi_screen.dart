import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/profile_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';

class UserUbahSandiScreen extends StatefulWidget {
  const UserUbahSandiScreen({super.key});

  @override
  State<UserUbahSandiScreen> createState() => _UserUbahSandiScreenState();
}

class _UserUbahSandiScreenState extends State<UserUbahSandiScreen> {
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
      _showError('Kata sandi saat ini wajib diisi.');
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
        const SnackBar(content: Text('Kata sandi berhasil diperbarui.')),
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
    final pass = _newController.text;
    final min6 = pass.length >= 6;
    final alphaNum =
        RegExp(r'[A-Za-z]').hasMatch(pass) && RegExp(r'[0-9]').hasMatch(pass);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const MindSyncBackAppBar(title: 'Ubah Kata Sandi'),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
        children: [
          const Text(
            'Jaga keamanan akunmu dengan kata sandi yang kuat dan mudah diingat.',
            style: TextStyle(
              fontSize: 13.5,
              color: AppColors.textSecondary,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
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
                  onChanged: (_) => setState(() {}),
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
                _buildRequirement('Minimal 6 karakter', min6),
                const SizedBox(height: 6),
                _buildRequirement('Kombinasi huruf dan angka (disarankan)', alphaNum),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
          child: MindSyncPrimaryButton(
            label: _isSaving ? 'Menyimpan...' : 'Simpan Kata Sandi',
            onPressed: _isSaving ? null : _simpanPassword,
          ),
        ),
      ),
    );
  }

  Widget _buildRequirement(String text, bool met) {
    return Row(
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 17,
          color: met ? AppColors.tertiary : AppColors.textSecondary,
        ),
        const SizedBox(width: 8),
        Text(
          text,
          style: TextStyle(
            fontSize: 12.5,
            color: met ? AppColors.tertiary : AppColors.textSecondary,
            fontWeight: met ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ],
    );
  }
}
