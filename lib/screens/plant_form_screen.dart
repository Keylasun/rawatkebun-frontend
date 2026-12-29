import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/plant_model.dart';
import '../providers/plant_provider.dart';
import '../utils/date_utils_wib.dart';
import '../widgets/plant_image.dart';

class PlantFormScreen extends StatefulWidget {
  const PlantFormScreen({super.key, this.existingPlant});

  final PlantModel? existingPlant;

  bool get isEditing => existingPlant != null;

  @override
  State<PlantFormScreen> createState() => _PlantFormScreenState();
}

class _PlantFormScreenState extends State<PlantFormScreen> {
  static const _jenisOptions = ['Indoor', 'Outdoor', 'Hidroponik'];
  static const _kondisiOptions = ['Sehat', 'Perlu Pupuk', 'Sakit'];
  static const Map<String, ({Color bg, Color accent, IconData icon, String imageAsset})>
      _kondisiStyles = {
    'Sehat': (
      bg: Color(0xFFEAF4EE),
      accent: Color(0xFF2F6649),
      icon: Icons.check_circle_outline_rounded,
      imageAsset: 'assets/images/conditions/sehat.jpg',
    ),
    'Perlu Pupuk': (
      bg: Color(0xFFFCF4E2),
      accent: Color(0xFF9A6B12),
      icon: Icons.eco_outlined,
      imageAsset: 'assets/images/conditions/perlu_pupuk.jpg',
    ),
    'Sakit': (
      bg: Color(0xFFFCECE8),
      accent: Color(0xFFB5452F),
      icon: Icons.healing_outlined,
      imageAsset: 'assets/images/conditions/sakit.jpg',
    ),
  };

  static const Map<String, Map<String, ({String ciri, String saran})>>
      _kondisiGuidesByJenis = {
    'Indoor': {
      'Sehat': (
        ciri: 'Daun hijau cerah & tidak terkulai, media tanam lembap wajar, bebas kutu putih di balik daun.',
        saran: 'Pertahankan cahaya tidak langsung & lap daun secara berkala.',
      ),
      'Perlu Pupuk': (
        ciri: 'Daun tua di bagian bawah menguning perlahan, tunas baru berhenti muncul atau ukurannya mengecil.',
        saran: 'Beri pupuk cair tanaman hias dosis ringan tiap 2–4 minggu.',
      ),
      'Sakit': (
        ciri: 'Daun lembek/cokelat di pangkal (overwatering), muncul bercak hitam, atau ada kutu putih/jamur.',
        saran: 'Kurangi siram, cek busuk akar, dan bersihkan hama dengan sabun insektisida.',
      ),
    },
    'Outdoor': {
      'Sehat': (
        ciri: 'Batang kokoh, daun rimbun segar, tahan sinar matahari, dan aktif bertunas/berbunga.',
        saran: 'Jaga penyiraman pagi/sore dan pangkas daun kering.',
      ),
      'Perlu Pupuk': (
        ciri: 'Daun pucat kekuningan (klorosis), batang kurus, atau bakal bunga/buah mudah rontok.',
        saran: 'Tambahkan kompos atau pupuk NPK seimbang sesuai fase tumbuh.',
      ),
      'Sakit': (
        ciri: 'Daun keriting/berlubang akibat hama (ulat, kutu daun), bercak karat/jamur, atau layu meski tanah basah.',
        saran: 'Pisahkan dari tanaman lain, buang bagian terinfeksi, dan semprot pestisida nabati.',
      ),
    },
    'Hidroponik': {
      'Sehat': (
        ciri: 'Akar putih bersih tidak berlendir, daun segar tegak, dan air nutrisi jernih.',
        saran: 'Pantau pH (5.5–6.5) dan ketinggian larutan AB Mix secara rutin.',
      ),
      'Perlu Pupuk': (
        ciri: 'Daun menguning merata dari bawah, pertumbuhan melambat, atau ujung daun tampak pucat (nutrisi kurang).',
        saran: 'Tambahkan larutan nutrisi AB Mix dan cek kadar PPM/EC air.',
      ),
      'Sakit': (
        ciri: 'Akar berubah cokelat berlendir & bau (busuk akar), air keruh/berlumut, atau tanaman layu mendadak.',
        saran: 'Kuras tandon, ganti air nutrisi baru, dan bersihkan akar yang membusuk.',
      ),
    },
  };

  ({
    String ciri,
    String saran,
    Color bg,
    Color accent,
    IconData icon,
    String imageAsset,
  }) _guideFor(String kondisi) {
    final style = _kondisiStyles[kondisi] ?? _kondisiStyles['Sehat']!;
    final byJenis =
        _kondisiGuidesByJenis[_selectedJenis] ?? _kondisiGuidesByJenis['Indoor']!;
    final text = byJenis[kondisi] ?? byJenis['Sehat']!;
    return (
      ciri: text.ciri,
      saran: text.saran,
      bg: style.bg,
      accent: style.accent,
      icon: style.icon,
      imageAsset: style.imageAsset,
    );
  }

  final _formKey = GlobalKey<FormState>();
  final _namaController = TextEditingController();
  final _intervalController = TextEditingController();
  final _catatanController = TextEditingController();
  final _customPhotoUrlController = TextEditingController();

  String _selectedJenis = 'Indoor';
  String _selectedKondisi = 'Sehat';
  late DateTime _tanggalTanam;
  late DateTime _terakhirDisiram;
  String _selectedPhoto = 'preset:indoor';
  String? _datePairError;
  Map<String, String> _serverFieldErrors = {};

  @override
  void initState() {
    super.initState();
    final today = DateUtilsWib.todayWib();
    final existing = widget.existingPlant;
    if (existing != null) {
      _namaController.text = existing.namaTanaman;
      _selectedJenis = existing.jenisTanaman;
      _selectedKondisi = existing.kondisiTanaman;
      _intervalController.text = existing.intervalSiramHari.toString();
      _catatanController.text = existing.catatanPerawatan ?? '';
      _tanggalTanam =
          DateUtilsWib.parseApiDate(existing.tanggalTanam) ?? today;
      _terakhirDisiram =
          DateUtilsWib.parseApiDate(existing.terakhirDisiram) ?? today;
      _selectedPhoto = existing.effectivePhoto;
      if (_selectedPhoto.startsWith('http')) {
        _customPhotoUrlController.text = _selectedPhoto;
      }
    } else {
      _intervalController.text = '3';
      _tanggalTanam = today;
      _terakhirDisiram = today;
      _selectedPhoto = 'preset:indoor';
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _intervalController.dispose();
    _catatanController.dispose();
    _customPhotoUrlController.dispose();
    super.dispose();
  }

  void _applyCatalogTemplate(PlantCatalogItem item) {
    setState(() {
      _namaController.text = item.nama;
      _selectedJenis = item.jenisTanaman;
      _intervalController.text = item.intervalSaranHari.toString();
      _selectedPhoto = item.fotoPreset;
      _customPhotoUrlController.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Template "${item.nama}" diterapkan!'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _pickDate({required bool isTanggalTanam}) async {
    final today = DateUtilsWib.todayWib();
    final initial = isTanggalTanam ? _tanggalTanam : _terakhirDisiram;
    final first = isTanggalTanam ? DateTime(2010) : _tanggalTanam;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial.isAfter(today)
          ? today
          : (initial.isBefore(first) ? first : initial),
      firstDate: first,
      lastDate: today,
    );
    if (picked == null) return;

    setState(() {
      if (isTanggalTanam) {
        _tanggalTanam = picked;
      } else {
        _terakhirDisiram = picked;
      }
      _validateDateOrder();
    });
  }

  bool _validateDateOrder() {
    if (_terakhirDisiram.isBefore(_tanggalTanam)) {
      _datePairError =
          'Tanggal terakhir disiram tidak boleh sebelum tanggal tanam.';
      return false;
    }
    _datePairError = null;
    return true;
  }

  Future<void> _pickImageFromDevice(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 720,
        maxHeight: 720,
        imageQuality: 70,
      );
      if (picked == null) return;

      final bytes = await picked.readAsBytes();
      final b64 = base64Encode(bytes);
      final dataUri = 'data:image/jpeg;base64,$b64';

      if (!mounted) return;
      setState(() {
        _selectedPhoto = dataUri;
        _customPhotoUrlController.clear();
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat mengakses kamera/galeri pada perangkat ini.'),
        ),
      );
    }
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _serverFieldErrors = {};
    });

    final formValid = _formKey.currentState!.validate();
    final dateValid = _validateDateOrder();
    setState(() {});
    if (!formValid || !dateValid) return;

    final customUrl = _customPhotoUrlController.text.trim();
    final finalPhoto = customUrl.isNotEmpty ? customUrl : _selectedPhoto;

    final payload = {
      'nama_tanaman': _namaController.text.trim(),
      'jenis_tanaman': _selectedJenis,
      'tanggal_tanam': DateUtilsWib.formatApiDate(_tanggalTanam),
      'interval_siram_hari': int.parse(_intervalController.text.trim()),
      'terakhir_disiram': DateUtilsWib.formatApiDate(_terakhirDisiram),
      'kondisi_tanaman': _selectedKondisi,
      'catatan_perawatan': _catatanController.text.trim(),
      'foto_url': finalPhoto,
    };

    final provider = context.read<PlantProvider>();
    final err = widget.isEditing
        ? await provider.updatePlant(widget.existingPlant!.id, payload)
        : await provider.createPlant(payload);

    if (!mounted) return;
    if (err != null) {
      setState(() => _serverFieldErrors = err.fieldErrors);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err.message),
          backgroundColor: const Color(0xFFB5452F),
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.isEditing
              ? 'Data tanaman berhasil diperbarui!'
              : 'Tanaman baru berhasil ditambahkan!',
        ),
        backgroundColor: const Color(0xFF2F6649),
      ),
    );
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PlantProvider>();
    final isSubmitting = provider.isSubmitting;
    final catalog = provider.catalog;

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        appBar: AppBar(
          title: Text(widget.isEditing ? 'Ubah Tanaman' : 'Tambah Tanaman'),
        ),
        body: SafeArea(
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                if (!widget.isEditing && catalog.isNotEmpty) ...[
                  const Text(
                    'Isi Cepat dari Katalog Populer',
                    style: TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E2822),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 38,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: catalog.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (_, index) {
                        final item = catalog[index];
                        return ActionChip(
                          avatar: const Icon(
                            Icons.auto_awesome_rounded,
                            size: 15,
                            color: Color(0xFF2F6649),
                          ),
                          label: Text(item.nama),
                          backgroundColor: const Color(0xFFE7F0EA),
                          side: BorderSide.none,
                          onPressed: isSubmitting
                              ? null
                              : () => _applyCatalogTemplate(item),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 16),
                ],
                _buildPhotoSection(isSubmitting),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE5E9E5)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextFormField(
                        controller: _namaController,
                        enabled: !isSubmitting,
                        decoration: _fieldDecoration(
                          label: 'Nama Tanaman *',
                          hint: 'contoh: Monstera Deliciosa',
                          errorText: _serverFieldErrors['nama_tanaman'],
                        ),
                        validator: (v) {
                          final t = v?.trim() ?? '';
                          if (t.isEmpty) return 'Nama tanaman wajib diisi';
                          if (t.length < 2 || t.length > 100) {
                            return 'Harus 2-100 karakter';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedJenis,
                        decoration: _fieldDecoration(
                          label: 'Jenis Tanaman *',
                          errorText: _serverFieldErrors['jenis_tanaman'],
                        ),
                        items: _jenisOptions
                            .map((j) =>
                                DropdownMenuItem(value: j, child: Text(j)))
                            .toList(),
                        onChanged: isSubmitting
                            ? null
                            : (val) {
                                if (val == null) return;
                                setState(() {
                                  _selectedJenis = val;
                                  if (_selectedPhoto.startsWith('preset:')) {
                                    _selectedPhoto =
                                        PlantModel.defaultPresetForJenis(val);
                                  }
                                });
                              },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Belum tahu kondisi tanamanmu?',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF5F6B64),
                            ),
                          ),
                          TextButton.icon(
                            onPressed: isSubmitting ? null : _showKondisiGuideSheet,
                            style: TextButton.styleFrom(
                              foregroundColor: const Color(0xFF2F6649),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            icon: const Icon(Icons.help_outline_rounded, size: 16),
                            label: const Text(
                              'Lihat Panduan Ciri',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        initialValue: _selectedKondisi,
                        decoration: _fieldDecoration(
                          label: 'Kondisi Tanaman *',
                          errorText: _serverFieldErrors['kondisi_tanaman'],
                        ),
                        items: _kondisiOptions
                            .map((k) =>
                                DropdownMenuItem(value: k, child: Text(k)))
                            .toList(),
                        onChanged: isSubmitting
                            ? null
                            : (val) {
                                if (val != null) {
                                  setState(() => _selectedKondisi = val);
                                }
                              },
                      ),
                      const SizedBox(height: 8),
                      _buildSelectedKondisiHint(),
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _intervalController,
                        enabled: !isSubmitting,
                        keyboardType: TextInputType.number,
                        decoration: _fieldDecoration(
                          label: 'Interval Siram (Hari) *',
                          hint: '1 - 365 hari',
                          errorText: _serverFieldErrors['interval_siram_hari'],
                        ),
                        validator: (v) {
                          final raw = v?.trim() ?? '';
                          if (raw.isEmpty) return 'Interval siram wajib diisi';
                          final n = int.tryParse(raw);
                          if (n == null || n < 1 || n > 365) {
                            return 'Masukkan angka bulat 1 sampai 365';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: _dateTile(
                              label: 'Tanggal Tanam *',
                              value: DateUtilsWib.formatReadableDate(
                                DateUtilsWib.formatApiDate(_tanggalTanam),
                              ),
                              onTap: isSubmitting
                                  ? null
                                  : () => _pickDate(isTanggalTanam: true),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _dateTile(
                              label: 'Terakhir Disiram *',
                              value: DateUtilsWib.formatReadableDate(
                                DateUtilsWib.formatApiDate(_terakhirDisiram),
                              ),
                              onTap: isSubmitting
                                  ? null
                                  : () => _pickDate(isTanggalTanam: false),
                            ),
                          ),
                        ],
                      ),
                      if (_datePairError != null ||
                          _serverFieldErrors['terakhir_disiram'] != null) ...[
                        const SizedBox(height: 6),
                        Text(
                          _datePairError ??
                              _serverFieldErrors['terakhir_disiram']!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFB5452F),
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      TextFormField(
                        controller: _catatanController,
                        enabled: !isSubmitting,
                        maxLines: 3,
                        maxLength: 500,
                        decoration: _fieldDecoration(
                          label: 'Catatan Perawatan (Opsional)',
                          hint: 'Contoh: Taruh dekat jendela timur, beri NPK tiap 2 minggu.',
                          errorText: _serverFieldErrors['catatan_perawatan'],
                        ),
                        validator: (v) {
                          if ((v?.trim().length ?? 0) > 500) {
                            return 'Maksimal 500 karakter';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: isSubmitting ? null : _submit,
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF2F6649),
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.4,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          widget.isEditing
                              ? 'Simpan Perubahan'
                              : 'Simpan Tanaman',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedKondisiHint() {
    final guide = _guideFor(_selectedKondisi);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: guide.bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: guide.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Image.asset(
              guide.imageAsset,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(guide.icon, size: 15, color: guide.accent),
                    const SizedBox(width: 4),
                    Text(
                      'Ciri $_selectedKondisi ($_selectedJenis)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: guide.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  guide.ciri,
                  style: TextStyle(
                    fontSize: 11.5,
                    color: guide.accent,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showKondisiGuideSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (sheetContext) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Panduan Kondisi ($_selectedJenis)',
                      style: const TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF1E2822),
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(sheetContext).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Text(
                'Cocokkan contoh visual & ciri fisik di bawah untuk tanaman $_selectedJenis. Untuk spesies tertentu, kamu juga bisa tanya di tab Asisten AI.',
                style: const TextStyle(fontSize: 12.5, color: Color(0xFF5F6B64)),
              ),
              const SizedBox(height: 14),
              ..._kondisiOptions.map((key) {
                final g = _guideFor(key);
                final isSelected = _selectedKondisi == key;
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: g.bg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isSelected
                          ? g.accent
                          : g.accent.withValues(alpha: 0.2),
                      width: isSelected ? 1.6 : 1,
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          g.imageAsset,
                          width: 72,
                          height: 72,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(g.icon, size: 17, color: g.accent),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    key,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: g.accent,
                                    ),
                                  ),
                                ),
                                FilledButton.tonal(
                                  onPressed: () {
                                    setState(() => _selectedKondisi = key);
                                    Navigator.of(sheetContext).pop();
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: Colors.white,
                                    foregroundColor: g.accent,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    minimumSize: Size.zero,
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: Text(
                                    isSelected ? 'Dipilih' : 'Pilih Ini',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Ciri: ${g.ciri}',
                              style: const TextStyle(
                                fontSize: 12,
                                color: Color(0xFF1E2822),
                                height: 1.35,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Saran: ${g.saran}',
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: Color(0xFF5F6B64),
                                height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoSection(bool isSubmitting) {
    final previewSource = _customPhotoUrlController.text.trim().isNotEmpty
        ? _customPhotoUrlController.text.trim()
        : _selectedPhoto;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E9E5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Foto Tanaman',
            style: TextStyle(
              fontSize: 14.5,
              fontWeight: FontWeight.w700,
              color: Color(0xFF1E2822),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Pilih foto bawaan sesuai jenis tumbuhan, ambil dari galeri/kamera, atau masukkan URL foto.',
            style: TextStyle(fontSize: 12, color: Color(0xFF5F6B64)),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              PlantImage(
                photoSource: previewSource,
                jenisTanaman: _selectedJenis,
                width: 84,
                height: 84,
                borderRadius: 14,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    OutlinedButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () => _pickImageFromDevice(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined, size: 17),
                      label: const Text('Pilih dari Galeri'),
                    ),
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: isSubmitting
                          ? null
                          : () => _pickImageFromDevice(ImageSource.camera),
                      icon: const Icon(Icons.camera_alt_outlined, size: 17),
                      label: const Text('Ambil Foto Kamera'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const Text(
            'Foto Preset Per Jenis Tumbuhan:',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF5F6B64),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              _presetOption('Indoor', 'preset:indoor'),
              const SizedBox(width: 8),
              _presetOption('Outdoor', 'preset:outdoor'),
              const SizedBox(width: 8),
              _presetOption('Hidroponik', 'preset:hidroponik'),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _customPhotoUrlController,
            enabled: !isSubmitting,
            onChanged: (_) => setState(() {}),
            decoration: _fieldDecoration(
              label: 'Atau URL Foto (Opsional)',
              hint: 'https://...',
              errorText: _serverFieldErrors['foto_url'],
            ),
            validator: (v) {
              final t = v?.trim() ?? '';
              if (t.isNotEmpty &&
                  !t.startsWith('http://') &&
                  !t.startsWith('https://')) {
                return 'URL foto harus diawali http:// atau https://';
              }
              return null;
            },
          ),
        ],
      ),
    );
  }

  Widget _presetOption(String label, String presetKey) {
    final isSelected = _customPhotoUrlController.text.trim().isEmpty &&
        _selectedPhoto == presetKey;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _selectedPhoto = presetKey;
            _customPhotoUrlController.clear();
          });
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? const Color(0xFF2F6649)
                  : const Color(0xFFE5E9E5),
              width: isSelected ? 2 : 1,
            ),
            color: isSelected ? const Color(0xFFE7F0EA) : Colors.white,
          ),
          child: Column(
            children: [
              PlantImage(
                photoSource: presetKey,
                jenisTanaman: label,
                width: double.infinity,
                height: 48,
                borderRadius: 8,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected
                      ? const Color(0xFF2F6649)
                      : const Color(0xFF5F6B64),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dateTile({
    required String label,
    required String value,
    VoidCallback? onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: InputDecorator(
        decoration: _fieldDecoration(label: label),
        child: Row(
          children: [
            const Icon(
              Icons.calendar_today_rounded,
              size: 16,
              color: Color(0xFF2F6649),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                value,
                style: const TextStyle(fontSize: 13),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _fieldDecoration({
    required String label,
    String? hint,
    String? errorText,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      errorText: errorText,
      filled: true,
      fillColor: const Color(0xFFFCFCFA),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDCE2DD)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFDCE2DD)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2F6649), width: 1.5),
      ),
    );
  }
}
