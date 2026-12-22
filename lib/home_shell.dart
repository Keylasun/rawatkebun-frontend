import 'package:flutter/material.dart';
import 'login_screen.dart';

class _DummyPlant {
  _DummyPlant({
    required this.id,
    required this.nama,
    required this.jenis,
    required this.kondisi,
    required this.intervalHari,
    required this.selisihHari,
    required this.catatan,
  });

  final int id;
  final String nama;
  final String jenis;
  final String kondisi;
  final int intervalHari;
  int selisihHari;
  final String catatan;
}

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  static const _jenisFilters = ['Semua', 'Indoor', 'Outdoor', 'Hidroponik'];

  final _searchController = TextEditingController();
  int _currentIndex = 0;
  String _selectedJenis = 'Semua';

  final List<_DummyPlant> _plants = [
    _DummyPlant(
      id: 1,
      nama: 'Monstera Deliciosa',
      jenis: 'Indoor',
      kondisi: 'Sehat',
      intervalHari: 3,
      selisihHari: -1,
      catatan: 'Taruh dekat jendela dengan cahaya tidak langsung.',
    ),
    _DummyPlant(
      id: 2,
      nama: 'Lidah Mertua',
      jenis: 'Indoor',
      kondisi: 'Sehat',
      intervalHari: 7,
      selisihHari: 0,
      catatan: 'Jangan siram berlebih agar akar tidak lembap.',
    ),
    _DummyPlant(
      id: 3,
      nama: 'Selada Keriting',
      jenis: 'Hidroponik',
      kondisi: 'Perlu Pupuk',
      intervalHari: 2,
      selisihHari: 1,
      catatan: 'Cek kadar nutrisi AB mix minggu ini.',
    ),
    _DummyPlant(
      id: 4,
      nama: 'Melati Putih',
      jenis: 'Outdoor',
      kondisi: 'Sakit',
      intervalHari: 2,
      selisihHari: 2,
      catatan: 'Ada bercak di beberapa daun bawah, pangkas ringan.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_DummyPlant> get _filteredPlants {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = _plants.where((plant) {
      final matchesJenis =
          _selectedJenis == 'Semua' || plant.jenis == _selectedJenis;
      final matchesQuery =
          query.isEmpty || plant.nama.toLowerCase().contains(query);
      return matchesJenis && matchesQuery;
    }).toList();

    filtered.sort((a, b) => a.selisihHari.compareTo(b.selisihHari));
    return filtered;
  }

  int get _dueTodayOrLateCount =>
      _plants.where((plant) => plant.selisihHari <= 0).length;

  String _statusLabel(int selisihHari) {
    if (selisihHari < 0) return 'Telat ${selisihHari.abs()} hari';
    if (selisihHari == 0) return 'Siram hari ini';
    if (selisihHari == 1) return 'Siram besok';
    return '$selisihHari hari lagi';
  }

  Color _statusBg(int selisihHari) {
    if (selisihHari < 0) return const Color(0xFFFCECE8);
    if (selisihHari == 0) return const Color(0xFFFBF3DC);
    return const Color(0xFFE7F0EA);
  }

  Color _statusFg(int selisihHari) {
    if (selisihHari < 0) return const Color(0xFFB5452F);
    if (selisihHari == 0) return const Color(0xFF9A6B12);
    return const Color(0xFF2F6649);
  }

  Color _kondisiFg(String kondisi) {
    switch (kondisi) {
      case 'Perlu Pupuk':
        return const Color(0xFF9A6B12);
      case 'Sakit':
        return const Color(0xFFB5452F);
      default:
        return const Color(0xFF2F6649);
    }
  }

  void _waterPlant(_DummyPlant plant) {
    setState(() {
      plant.selisihHari = plant.intervalHari;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${plant.nama} ditandai sudah disiram. Jadwal berikutnya ${plant.intervalHari} hari lagi.',
        ),
      ),
    );
  }

  void _confirmLogout() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text(
          'Sesi lokal akan dibersihkan dan kamu akan kembali ke halaman login.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(dialogContext).pop();
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB5452F),
            ),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  Widget _buildKebunTab() {
    final visiblePlants = _filteredPlants;
    final dueCount = _dueTodayOrLateCount;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Halo, Zahra',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E2822),
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Selasa, 22 Desember 2026',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF5F6B64),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: dueCount > 0
                          ? const Color(0xFFFBF3DC)
                          : const Color(0xFFE7F0EA),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      dueCount > 0 ? '$dueCount perlu disiram' : 'Semua aman',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: dueCount > 0
                            ? const Color(0xFF9A6B12)
                            : const Color(0xFF2F6649),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Cari nama tanaman...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF5F6B64),
                  ),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear_rounded, size: 18),
                        ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE5E9E5)),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFE5E9E5)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFF2F6649)),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _jenisFilters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, index) {
                    final jenis = _jenisFilters[index];
                    final isSelected = _selectedJenis == jenis;
                    return ChoiceChip(
                      label: Text(jenis),
                      selected: isSelected,
                      showCheckmark: false,
                      onSelected: (_) => setState(() => _selectedJenis = jenis),
                      selectedColor: const Color(0xFFE7F0EA),
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w500,
                        color: isSelected
                            ? const Color(0xFF2F6649)
                            : const Color(0xFF5F6B64),
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? const Color(0xFF2F6649)
                            : const Color(0xFFDCE2DD),
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 14),
              Expanded(
                child: visiblePlants.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.yard_outlined,
                              size: 44,
                              color: Color(0xFF9AA59E),
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Tanaman tidak ditemukan',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF1E2822),
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Coba ubah kata kunci atau reset filter jenis.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF5F6B64),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _selectedJenis = 'Semua');
                              },
                              child: const Text('Reset filter'),
                            ),
                          ],
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.only(bottom: 92),
                        itemCount: visiblePlants.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, index) =>
                            _buildPlantCard(visiblePlants[index]),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlantCard(_DummyPlant plant) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E9E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: const Color(0xFFE7F0EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  plant.jenis == 'Hidroponik'
                      ? Icons.water_drop_outlined
                      : plant.jenis == 'Outdoor'
                          ? Icons.wb_sunny_outlined
                          : Icons.local_florist_outlined,
                  color: const Color(0xFF2F6649),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plant.nama,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF1E2822),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${plant.jenis} • ${plant.kondisi} • tiap ${plant.intervalHari} hari',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: _kondisiFg(plant.kondisi),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            plant.catatan,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF5F6B64),
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _statusBg(plant.selisihHari),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _statusLabel(plant.selisihHari),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _statusFg(plant.selisihHari),
                  ),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _waterPlant(plant),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF2F6649),
                  backgroundColor: const Color(0xFFF1F6F3),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.water_drop_rounded, size: 16),
                label: const Text(
                  'Siram',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildProfilTab() {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Profil Tim',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E2822),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Anggota kelompok Tugas Besar Pemrograman IV',
            style: TextStyle(fontSize: 13, color: Color(0xFF5F6B64)),
          ),
          const SizedBox(height: 18),
          _buildMemberCard(
            initials: 'ZN',
            name: "Zahra Nur'azijah Lutfiani",
            npm: '714240052',
            role: 'Repo, Backend Auth/JWT, Flutter Auth & Notifikasi',
          ),
          const SizedBox(height: 12),
          _buildMemberCard(
            initials: 'KS',
            name: 'Keyla Sun',
            npm: '714240048',
            role: 'Postman & Seed Data, Backend CRUD, Flutter Kebun & Form',
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: _confirmLogout,
            style: OutlinedButton.styleFrom(
              foregroundColor: const Color(0xFFB5452F),
              side: const BorderSide(color: Color(0xFFE5C4BC)),
              minimumSize: const Size.fromHeight(48),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.logout_rounded, size: 18),
            label: const Text(
              'Keluar dari Akun',
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMemberCard({
    required String initials,
    required String name,
    required String npm,
    required String role,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E9E5)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: const Color(0xFFE7F0EA),
            child: Text(
              initials,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                color: Color(0xFF2F6649),
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E2822),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'NPM $npm',
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2F6649),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  role,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF5F6B64),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTentangTab() {
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Tentang Aplikasi',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E2822),
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFE5E9E5)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.eco_rounded, color: Color(0xFF2F6649), size: 28),
                    SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'RawatKebun',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E2822),
                          ),
                        ),
                        Text(
                          'Versi 0.1.0 — Kerangka UI Progress 1',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Color(0xFF5F6B64),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 16),
                Text(
                  'Deskripsi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E2822),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'RawatKebun adalah aplikasi jurnal perawatan tanaman berbasis Flutter untuk mencatat koleksi tanaman, memantau kondisi kesehatan, menghitung jadwal siram otomatis, serta mengirim pengingat lokal.',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF5F6B64),
                    height: 1.45,
                  ),
                ),
                SizedBox(height: 14),
                Text(
                  'Teknologi',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E2822),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Flutter (Android) • Go (Gin + GORM) • MySQL • JWT Authentication',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF5F6B64),
                  ),
                ),
                SizedBox(height: 14),
                Text(
                  'Mata Kuliah',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF1E2822),
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Pemrograman IV (Pemrograman Mobile) — D4 Teknik Informatika, ULBI',
                  style: TextStyle(
                    fontSize: 13.5,
                    color: Color(0xFF5F6B64),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildKebunTab(),
      _buildProfilTab(),
      _buildTentangTab(),
    ];

    return Scaffold(
      body: pages[_currentIndex],
      floatingActionButton: _currentIndex == 0
          ? FloatingActionButton.extended(
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text(
                      'Form Tambah Tanaman menyusul di tahap integrasi API.',
                    ),
                  ),
                );
              },
              backgroundColor: const Color(0xFF2F6649),
              foregroundColor: Colors.white,
              icon: const Icon(Icons.add_rounded),
              label: const Text('Tambah'),
            )
          : null,
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: Colors.white,
        selectedItemColor: const Color(0xFF2F6649),
        unselectedItemColor: const Color(0xFF7B8780),
        selectedFontSize: 12,
        unselectedFontSize: 12,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.yard_outlined),
            activeIcon: Icon(Icons.yard_rounded),
            label: 'Kebun',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people_outline_rounded),
            activeIcon: Icon(Icons.people_rounded),
            label: 'Profil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.info_outline_rounded),
            activeIcon: Icon(Icons.info_rounded),
            label: 'Tentang',
          ),
        ],
      ),
    );
  }
}