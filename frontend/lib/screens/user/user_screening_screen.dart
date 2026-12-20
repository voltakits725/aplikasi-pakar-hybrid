import 'package:flutter/material.dart';
import '../../services/api_service.dart';
import '../../services/skrining_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/mindsync_components.dart';
import 'user_result_screen.dart';

class UserScreeningScreen extends StatefulWidget {
  const UserScreeningScreen({super.key});

  @override
  State<UserScreeningScreen> createState() => _UserScreeningScreenState();
}

class _UserScreeningScreenState extends State<UserScreeningScreen> {
  int _currentStep = 0;
  bool _isLoadingForm = true;
  bool _isSubmitting = false;
  String? _errorMessage;

  // Batas slider & nilai input numerik
  double _tidurMin = 0;
  double _tidurMax = 12;
  double _kerjaMin = 0;
  double _kerjaMax = 16;
  double _durasiTidur = 7.0;
  double _jamKerja = 8.0;

  // Data pertanyaan & opsi skala dari GET /api/v1/karyawan/skrining/form
  List<Map<String, dynamic>> _phqQuestions = [];
  List<Map<String, dynamic>> _phqOptions = [];
  List<Map<String, dynamic>> _pssQuestions = [];
  List<Map<String, dynamic>> _pssOptions = [];
  List<Map<String, dynamic>> _cfSymptoms = [];
  List<Map<String, dynamic>> _cfOptions = [];

  // Jawaban user disimpan per ID database
  final Map<int, int> _phqAnswers = {};
  final Map<int, int> _pssAnswers = {};
  final Map<int, double> _cfAnswers = {};

  final List<String> _stepHeadings = [
    'Rutinitas Harianmu',
    'Suasana Hati & Energi (PHQ)',
    'Tekanan Sehari-hari (PSS-10)',
    'Hal yang Memicu Pikiranmu (CF)',
  ];

  final List<String> _stepDescriptions = [
    'Geser pengatur sesuai rata-rata waktu istirahat dan jam kerjamu dalam 2 minggu terakhir.',
    'Dalam 2 minggu terakhir, seberapa sering kamu merasakan hal-hal berikut?',
    'Dalam sebulan terakhir, seberapa sering kamu mengalami situasi ini?',
    'Pilih tingkat keyakinanmu terhadap kondisi pemicu stres berikut ini.',
  ];

  @override
  void initState() {
    super.initState();
    _loadForm();
  }

  List<Map<String, dynamic>> _toMapList(dynamic raw) {
    if (raw is! List) return [];
    return raw.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> _loadForm() async {
    setState(() {
      _isLoadingForm = true;
      _errorMessage = null;
    });

    try {
      final form = await SkriningService.getFormSkrining();
      final phqList = _toMapList(form['kuesioner_phq']);
      final pssList = _toMapList(form['kuesioner_pss10']);
      final cfList = _toMapList(form['gejala_cf']);
      final numerikList = _toMapList(form['input_numerik']);

      for (final item in numerikList) {
        final kode = item['kode_variabel'];
        if (kode == 'TIDUR') {
          _tidurMin = (item['min_nilai'] as num).toDouble();
          _tidurMax = (item['max_nilai'] as num).toDouble();
        } else if (kode == 'JAM_KERJA') {
          _kerjaMin = (item['min_nilai'] as num).toDouble();
          _kerjaMax = (item['max_nilai'] as num).toDouble();
        }
      }

      _phqAnswers.clear();
      for (final q in phqList) {
        _phqAnswers[q['id'] as int] = (q['skor_min'] as num).toInt();
      }
      _pssAnswers.clear();
      for (final q in pssList) {
        _pssAnswers[q['id'] as int] = (q['skor_min'] as num).toInt();
      }
      _cfAnswers.clear();
      for (final g in cfList) {
        _cfAnswers[g['id'] as int] = 0.0;
      }

      if (!mounted) return;
      setState(() {
        _phqQuestions = phqList;
        _phqOptions = _toMapList(form['skala_phq']);
        _pssQuestions = pssList;
        _pssOptions = _toMapList(form['skala_pss10']);
        _cfSymptoms = cfList;
        _cfOptions = _toMapList(form['skala_cf_user']);
        _durasiTidur = _durasiTidur.clamp(_tidurMin, _tidurMax);
        _jamKerja = _jamKerja.clamp(_kerjaMin, _kerjaMax);
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) {
        setState(() => _isLoadingForm = false);
      }
    }
  }

  Future<void> _finishScreening() async {
    setState(() => _isSubmitting = true);

    try {
      final jawabanKuesioner = <Map<String, dynamic>>[
        ..._phqQuestions.map((q) {
          final id = q['id'] as int;
          return {'kuesioner_id': id, 'skor': _phqAnswers[id] ?? 0};
        }),
        ..._pssQuestions.map((q) {
          final id = q['id'] as int;
          return {'kuesioner_id': id, 'skor': _pssAnswers[id] ?? 0};
        }),
      ];

      final jawabanCf = _cfSymptoms.map((g) {
        final id = g['id'] as int;
        return {'gejala_cf_id': id, 'cf_user': _cfAnswers[id] ?? 0.0};
      }).toList();

      final result = await SkriningService.submitSkrining(
        durasiTidur: _durasiTidur,
        jamKerja: _jamKerja,
        jawabanKuesioner: jawabanKuesioner,
        jawabanCf: jawabanCf,
      );

      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => UserResultScreen(resultData: result),
        ),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message), backgroundColor: AppColors.error),
      );
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  Widget _buildStepHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _stepHeadings[_currentStep],
          style: const TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          _stepDescriptions[_currentStep],
          style: const TextStyle(
            fontSize: 13.5,
            color: AppColors.textSecondary,
            height: 1.45,
          ),
        ),
      ],
    );
  }

  Widget _buildStep1Rutinitas() {
    final tidurDivisions = ((_tidurMax - _tidurMin) * 2).round();
    final kerjaDivisions = ((_kerjaMax - _kerjaMin) * 2).round();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        _buildStepHeader(),
        const SizedBox(height: 20),
        _buildSliderCard(
          icon: Icons.bedtime_outlined,
          title: 'Waktu Tidur Harian',
          valueLabel: '${_durasiTidur.toStringAsFixed(1)} Jam',
          value: _durasiTidur,
          min: _tidurMin,
          max: _tidurMax,
          divisions: tidurDivisions > 0 ? tidurDivisions : 24,
          minLabel: '${_tidurMin.toInt()} jam',
          midLabel: '${((_tidurMin + _tidurMax) / 2).toInt()} jam',
          maxLabel: '${_tidurMax.toInt()} jam',
          helperInfo: 'Rata-rata istirahat ideal: 7–8 jam per hari.',
          onChanged: (v) => setState(() => _durasiTidur = v),
        ),
        const SizedBox(height: 16),
        _buildSliderCard(
          icon: Icons.schedule_rounded,
          title: 'Jam Kerja Harian',
          valueLabel: '${_jamKerja.toStringAsFixed(1)} Jam',
          value: _jamKerja,
          min: _kerjaMin,
          max: _kerjaMax,
          divisions: kerjaDivisions > 0 ? kerjaDivisions : 32,
          minLabel: '${_kerjaMin.toInt()} jam',
          midLabel: '${((_kerjaMin + _kerjaMax) / 2).toInt()} jam',
          maxLabel: '${_kerjaMax.toInt()} jam',
          helperInfo: 'Standar jam kerja normal: 7–8 jam per hari.',
          onChanged: (v) => setState(() => _jamKerja = v),
        ),
      ],
    );
  }

  Widget _buildSliderCard({
    required IconData icon,
    required String title,
    required String valueLabel,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required String minLabel,
    required String midLabel,
    required String maxLabel,
    String? helperInfo,
    required ValueChanged<double> onChanged,
  }) {
    return MindSyncCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: const BoxDecoration(
                  color: AppColors.primarySoft,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 20),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              MindSyncPillBadge(
                text: valueLabel,
                textColor: AppColors.primary,
                bgColor: AppColors.primarySoft,
              ),
            ],
          ),
          const SizedBox(height: 16),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: AppColors.primary,
              inactiveTrackColor: AppColors.primarySoft,
              thumbColor: AppColors.primary,
              trackHeight: 6,
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  minLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  midLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                Text(
                  maxLabel,
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          if (helperInfo != null) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    helperInfo,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildQuestionStep({
    required List<Map<String, dynamic>> questions,
    required Map<int, int> answers,
    required List<Map<String, dynamic>> options,
  }) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: questions.length + 1,
      itemBuilder: (context, idx) {
        if (idx == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: _buildStepHeader(),
          );
        }
        final soal = questions[idx - 1];
        final soalId = soal['id'] as int;
        final nomor = soal['nomor_urut'];
        final teks = (soal['pertanyaan'] as String?) ?? '';

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: MindSyncCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$nomor. $teks',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 10,
                  children: options.map((opt) {
                    final val = (opt['nilai'] as num).toInt();
                    final label = (opt['label'] as String?) ?? '$val';
                    final selected = answers[soalId] == val;
                    return GestureDetector(
                      onTap: () => setState(() => answers[soalId] = val),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 9,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary
                              : AppColors.surfaceLow,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          label,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : AppColors.textPrimary,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStep4Pemicu() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      itemCount: _cfSymptoms.length + 1,
      itemBuilder: (context, idx) {
        if (idx == 0) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: _buildStepHeader(),
          );
        }
        final item = _cfSymptoms[idx - 1];
        final gejalaId = item['id'] as int;
        final kategori = (item['kategori_pemicu'] as String?) ?? '';
        final teks = (item['nama_gejala'] as String?) ?? '';

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: MindSyncCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                MindSyncPillBadge(
                  text: kategori,
                  textColor: AppColors.primary,
                  bgColor: AppColors.primarySoft,
                ),
                const SizedBox(height: 10),
                Text(
                  teks,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceLow,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: AppColors.border.withValues(alpha: 0.6),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<double>(
                      value: _cfAnswers[gejalaId] ?? 0.0,
                      isExpanded: true,
                      icon: const Icon(
                        Icons.keyboard_arrow_down_rounded,
                        color: AppColors.textSecondary,
                      ),
                      items: _cfOptions.map((opt) {
                        final val = (opt['nilai'] as num).toDouble();
                        final label = (opt['label'] as String?) ?? '$val';
                        return DropdownMenuItem<double>(
                          value: val,
                          child: Text(
                            '$label ($val)',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        );
                      }).toList(),
                      onChanged: (v) {
                        if (v != null) {
                          setState(() => _cfAnswers[gejalaId] = v);
                        }
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingForm) {
      return const Scaffold(
        backgroundColor: AppColors.background,
        appBar: MindSyncBackAppBar(title: 'Cek Kondisi'),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    if (_errorMessage != null) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: const MindSyncBackAppBar(title: 'Cek Kondisi'),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: MindSyncCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _errorMessage!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: AppColors.error),
                  ),
                  const SizedBox(height: 14),
                  MindSyncPrimaryButton(
                    label: 'Muat Ulang Form',
                    onPressed: _loadForm,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    final pages = [
      _buildStep1Rutinitas(),
      _buildQuestionStep(
        questions: _phqQuestions,
        answers: _phqAnswers,
        options: _phqOptions,
      ),
      _buildQuestionStep(
        questions: _pssQuestions,
        answers: _pssAnswers,
        options: _pssOptions,
      ),
      _buildStep4Pemicu(),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: MindSyncBackAppBar(
        title: 'Cek Kondisi',
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: MindSyncPillBadge(
                text: '${_currentStep + 1} / 4',
                textColor: AppColors.primary,
                bgColor: AppColors.primarySoft,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 4),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (_currentStep + 1) / 4,
                minHeight: 6,
                backgroundColor: AppColors.primarySoft,
                color: AppColors.primary,
              ),
            ),
          ),
          Expanded(child: pages[_currentStep]),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 14),
          decoration: const BoxDecoration(
            color: AppColors.surface,
            border: Border(top: BorderSide(color: AppColors.surfaceContainer)),
          ),
          child: Row(
            children: [
              if (_currentStep > 0) ...[
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSubmitting
                        ? null
                        : () => setState(() => _currentStep--),
                    child: const Text('Sebelumnya'),
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: MindSyncPrimaryButton(
                  label: _currentStep < 3
                      ? 'Lanjut'
                      : (_isSubmitting ? 'Menghitung...' : 'Lihat Hasilku'),
                  onPressed: _isSubmitting
                      ? null
                      : () {
                          if (_currentStep < 3) {
                            setState(() => _currentStep++);
                          } else {
                            _finishScreening();
                          }
                        },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
