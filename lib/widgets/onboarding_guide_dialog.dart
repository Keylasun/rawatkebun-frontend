import 'package:flutter/material.dart';

class OnboardingGuideDialog extends StatefulWidget {
  const OnboardingGuideDialog({super.key});

  static Future<void> show(BuildContext context) {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (_) => const OnboardingGuideDialog(),
    );
  }

  @override
  State<OnboardingGuideDialog> createState() => _OnboardingGuideDialogState();
}

class _OnboardingGuideDialogState extends State<OnboardingGuideDialog> {
  final PageController _pageController = PageController();
  int _pageIndex = 0;

  static const _steps = <({
    IconData icon,
    String badge,
    String title,
    String description,
    String hint,
  })>[
    (
      icon: Icons.add_circle_outline_rounded,
      badge: 'Tombol + Tambah',
      title: 'Tambah Tanaman Baru',
      description:
          'Ketuk tombol hijau "+ Tambah" di kanan bawah untuk mencatat tanaman baru beserta foto, jadwal siram, dan kondisinya.',
      hint: 'Bingung menentukan kondisi Sehat / Perlu Pupuk / Sakit? Tersedia panduan ciri bergambar di dalam form.',
    ),
    (
      icon: Icons.water_drop_outlined,
      badge: 'Tombol Siram & Detail',
      title: 'Pantau & Siram Tanaman',
      description:
          'Tekan "Siram" pada kartu tanaman untuk mencatat penyiraman hari ini. Tombol otomatis berubah menjadi "Sudah Disiram".',
      hint: 'Ketuk kartu tanaman untuk melihat rekomendasi perawatan, checklist interaktif, dan tombol Tambah ke Google Calendar.',
    ),
    (
      icon: Icons.tune_rounded,
      badge: 'Cari, Filter, & Grid',
      title: 'Atur Tampilan Kebun',
      description:
          'Gunakan kolom pencarian atau filter jenis (Indoor, Outdoor, Hidroponik) dan kondisi. Ketuk ikon kotak/daftar di kanan atas untuk ganti mode List atau Grid.',
      hint: 'Ketuk kartu "Total Koleksi" atau "Butuh Rawat" di atas untuk memfilter dengan cepat.',
    ),
    (
      icon: Icons.auto_awesome_outlined,
      badge: 'Tab Navigasi Bawah',
      title: 'Asisten AI, Profil, & Tentang',
      description:
          'Gunakan tab Asisten AI untuk bertanya seputar perawatan tanamanmu, dan tab Profil untuk uji pengingat notifikasi lokal atau keluar akun.',
      hint: 'Panduan ini bisa dibuka lagi kapan saja lewat ikon (?) di kanan atas halaman Kebun.',
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextOrClose() {
    if (_pageIndex < _steps.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLast = _pageIndex == _steps.length - 1;

    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  size: 20,
                  color: Color(0xFF2F6649),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Panduan Singkat RawatKebun',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF1E2822),
                    ),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF5F6B64),
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: const Text('Lewati', style: TextStyle(fontSize: 12.5)),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 245,
              child: PageView.builder(
                controller: _pageController,
                itemCount: _steps.length,
                onPageChanged: (idx) => setState(() => _pageIndex = idx),
                itemBuilder: (_, idx) {
                  final step = _steps[idx];
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          color: const Color(0xFFE7F0EA),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Icon(
                          step.icon,
                          size: 32,
                          color: const Color(0xFF2F6649),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF1F6F3),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          step.badge,
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF2F6649),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        step.title,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w800,
                          color: Color(0xFF1E2822),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        step.description,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 12.5,
                          color: Color(0xFF4F5D55),
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        step.hint,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 11.5,
                          color: Color(0xFF7B8780),
                          height: 1.35,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_steps.length, (i) {
                final active = i == _pageIndex;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: active ? 18 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: active
                        ? const Color(0xFF2F6649)
                        : const Color(0xFFD5DED8),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _nextOrClose,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF2F6649),
                  foregroundColor: Colors.white,
                  minimumSize: const Size.fromHeight(44),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  isLast ? 'Mulai Gunakan' : 'Lanjut',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
