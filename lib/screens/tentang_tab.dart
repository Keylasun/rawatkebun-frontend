import 'package:flutter/material.dart';

class TentangTab extends StatelessWidget {
  const TentangTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Tentang Aplikasi',
            style: TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E2822),
              letterSpacing: -0.4,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFFE5E9E5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE7F0EA),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.eco_rounded,
                        color: Color(0xFF2F6649),
                        size: 30,
                      ),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RawatKebun',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1E2822),
                            ),
                          ),
                          Text(
                            'Versi 1.0.0 — Tugas Besar Pemrograman IV',
                            style: TextStyle(
                              fontSize: 12.5,
                              color: Color(0xFF5F6B64),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                _sectionTitle('Deskripsi Aplikasi'),
                const Text(
                  'RawatKebun adalah aplikasi mobile Android berbasis Flutter untuk mencatat koleksi tanaman hias maupun urban farming, memantau kondisi kesehatan tanaman, menghitung jadwal penyiraman berikutnya secara otomatis, memberikan rekomendasi perawatan per tumbuhan, menghubungkan jadwal ke Google Calendar, serta menyediakan Asisten Kebun AI.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF5F6B64),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                _sectionTitle('Tujuan'),
                const Text(
                  'Membantu penghobi tanaman agar tidak melewatkan jadwal penyiraman, mencegah overwatering, dan memiliki panduan perawatan terstruktur untuk setiap jenis tumbuhan (Indoor, Outdoor, dan Hidroponik).',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF5F6B64),
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 16),
                _sectionTitle('Fitur & Teknologi Utama'),
                _bullet('Flutter (Android) + Provider State Management + Dio REST API'),
                _bullet('Backend Go (Gin + GORM) + MySQL + JWT Authentication'),
                _bullet('Foto tanaman per jenis (preset, kamera/galeri, atau URL)'),
                _bullet('Rekomendasi perawatan & checklist interaktif tiap tumbuhan'),
                _bullet('Integrasi Google Calendar (Instant & API Sync) + Notifikasi Lokal'),
                _bullet('Asisten Kebun AI (Gemini AI / Smart Botanical Engine)'),
                const SizedBox(height: 16),
                _sectionTitle('Tim Pembuat & Institusi'),
                const Text(
                  '• Zahra Nur\'azijah Lutfiani (NPM 714240052)\n'
                  '• Keyla Sun (NPM 714240048)\n\n'
                  'Program Studi D4 Teknik Informatika\n'
                  'Universitas Logistik dan Bisnis Internasional (ULBI)',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF1E2822),
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 13.5,
          fontWeight: FontWeight.w700,
          color: Color(0xFF1E2822),
        ),
      ),
    );
  }

  Widget _bullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            '• ',
            style: TextStyle(
              color: Color(0xFF2F6649),
              fontWeight: FontWeight.w700,
            ),
          ),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF5F6B64),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
