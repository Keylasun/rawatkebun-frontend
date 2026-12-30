import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../models/plant_model.dart';
import '../providers/auth_provider.dart';
import '../providers/plant_provider.dart';
import '../services/google_calendar_service.dart';
import '../utils/date_utils_wib.dart';
import '../widgets/plant_image.dart';
import 'plant_form_screen.dart';

class PlantDetailScreen extends StatefulWidget {
  const PlantDetailScreen({
    super.key,
    required this.plantId,
    required this.initialPlant,
    required this.onAskAiForPlant,
  });

  final int plantId;
  final PlantModel initialPlant;
  final void Function(PlantModel plant) onAskAiForPlant;

  @override
  State<PlantDetailScreen> createState() => _PlantDetailScreenState();
}

class _PlantDetailScreenState extends State<PlantDetailScreen> {
  late PlantModel _plant;
  Set<int> _checkedSteps = {};
  bool _isSyncingCalendar = false;
  bool _isUpdatingCondition = false;

  @override
  void initState() {
    super.initState();
    _plant = widget.initialPlant;
    _loadChecklist();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final fresh =
          await context.read<PlantProvider>().fetchPlantDetail(widget.plantId);
      if (fresh != null && mounted) {
        setState(() => _plant = fresh);
      }
    });
  }

  Future<void> _loadChecklist() async {
    final steps =
        await context.read<PlantProvider>().getChecklistForPlant(widget.plantId);
    if (mounted) {
      setState(() => _checkedSteps = steps);
    }
  }

  Future<void> _toggleStep(int index) async {
    await context
        .read<PlantProvider>()
        .toggleCareChecklistStep(widget.plantId, index);
    await _loadChecklist();
  }

  Future<void> _resetChecklist() async {
    await context.read<PlantProvider>().clearCareChecklist(widget.plantId);
    await _loadChecklist();
  }

  Future<void> _markAsHealthy() async {
    if (_isUpdatingCondition) return;
    setState(() => _isUpdatingCondition = true);
    final provider = context.read<PlantProvider>();

    final err = await provider.updatePlant(_plant.id, {
      'nama_tanaman': _plant.namaTanaman,
      'jenis_tanaman': _plant.jenisTanaman,
      'tanggal_tanam': _plant.tanggalTanam,
      'interval_siram_hari': _plant.intervalSiramHari,
      'terakhir_disiram': _plant.terakhirDisiram,
      'kondisi_tanaman': 'Sehat',
      'catatan_perawatan': _plant.catatanPerawatan,
      'foto_url': _plant.fotoUrl,
    });

    if (!mounted) return;
    if (err == null) {
      await provider.clearCareChecklist(_plant.id);
      final fresh = provider.findById(_plant.id) ??
          await provider.fetchPlantDetail(_plant.id);
      if (fresh != null && mounted) {
        setState(() => _plant = fresh);
      }
      await _loadChecklist();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${_plant.namaTanaman} berhasil ditandai Sehat!'),
          backgroundColor: const Color(0xFF2F6649),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err.message),
          backgroundColor: const Color(0xFFB5452F),
        ),
      );
    }

    if (mounted) {
      setState(() => _isUpdatingCondition = false);
    }
  }

  Future<void> _waterNow() async {
    final updated = await context.read<PlantProvider>().waterPlant(_plant.id);
    if (!mounted) return;
    if (updated != null) {
      setState(() => _plant = updated);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${updated.namaTanaman} berhasil disiram! Jadwal berikutnya ${DateUtilsWib.formatReadableDate(updated.jadwalSiramBerikutnya)}.',
          ),
          backgroundColor: const Color(0xFF2F6649),
        ),
      );
    }
  }

  Future<void> _openInstantGoogleCalendar() async {
    final calendar = context.read<GoogleCalendarService>();
    final opened = await calendar.openInstantCalendarEvent(_plant);
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka Google Calendar di perangkat ini.'),
          backgroundColor: Color(0xFFB5452F),
        ),
      );
    }
  }

  Future<void> _syncGoogleCalendarApi() async {
    setState(() => _isSyncingCalendar = true);
    final calendar = context.read<GoogleCalendarService>();
    final plantProvider = context.read<PlantProvider>();
    final authProvider = context.read<AuthProvider>();

    final result = await calendar.syncPlantEventViaApi(_plant);
    if (result.success && result.eventId != null) {
      final updated =
          await plantProvider.saveCalendarEventId(_plant.id, result.eventId);
      if (updated != null && mounted) {
        setState(() => _plant = updated);
      }
      await authProvider.refreshGoogleEmail();
    }

    if (!mounted) return;
    setState(() => _isSyncingCalendar = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success
            ? const Color(0xFF2F6649)
            : const Color(0xFFB5452F),
      ),
    );
  }

  Future<void> _openEdit() async {
    final updated = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => PlantFormScreen(existingPlant: _plant),
      ),
    );
    if (updated == true && mounted) {
      final refreshed = context.read<PlantProvider>().findById(_plant.id);
      if (refreshed != null) {
        setState(() => _plant = refreshed);
      }
    }
  }

  Future<void> _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hapus Tanaman?'),
        content: Text(
          'Tanaman "${_plant.namaTanaman}" dan jadwal pengingatnya akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFB5452F),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final err = await context.read<PlantProvider>().deletePlant(_plant.id);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(err),
          backgroundColor: const Color(0xFFB5452F),
        ),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${_plant.namaTanaman} berhasil dihapus.'),
      ),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final plantProvider = context.watch<PlantProvider>();
    final isWatering = plantProvider.isWatering(_plant.id);
    final isDeleting = plantProvider.isDeleting(_plant.id);
    final rec = _plant.rekomendasiPerawatan;
    final hasSyncedCal = (_plant.googleCalendarEventId ?? '').isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(_plant.namaTanaman),
        actions: [
          IconButton(
            tooltip: 'Ubah Tanaman',
            onPressed: isDeleting ? null : _openEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Hapus Tanaman',
            onPressed: isDeleting ? null : _confirmDelete,
            icon: isDeleting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFB5452F),
                  ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: [
            Hero(
              tag: 'plant-photo-${_plant.id}',
              child: PlantImage(
                photoSource: _plant.effectivePhoto,
                jenisTanaman: _plant.jenisTanaman,
                width: double.infinity,
                height: 220,
                borderRadius: 20,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                _pill(
                  _plant.jenisTanaman,
                  const Color(0xFFE7F0EA),
                  const Color(0xFF2F6649),
                ),
                const SizedBox(width: 8),
                _pill(
                  _plant.kondisiTanaman,
                  _plant.kondisiTanaman == 'Sakit'
                      ? const Color(0xFFFCECE8)
                      : _plant.kondisiTanaman == 'Perlu Pupuk'
                          ? const Color(0xFFFBF3DC)
                          : const Color(0xFFE7F0EA),
                  _plant.kondisiTanaman == 'Sakit'
                      ? const Color(0xFFB5452F)
                      : _plant.kondisiTanaman == 'Perlu Pupuk'
                          ? const Color(0xFF9A6B12)
                          : const Color(0xFF2F6649),
                ),
                const Spacer(),
                _pill(
                  DateUtilsWib.wateringStatusLabel(_plant.selisihHari),
                  _plant.selisihHari < 0
                      ? const Color(0xFFFCECE8)
                      : _plant.selisihHari == 0
                          ? const Color(0xFFFBF3DC)
                          : const Color(0xFFE7F0EA),
                  _plant.selisihHari < 0
                      ? const Color(0xFFB5452F)
                      : _plant.selisihHari == 0
                          ? const Color(0xFF9A6B12)
                          : const Color(0xFF2F6649),
                ),
              ],
            ),
            const SizedBox(height: 14),
            FilledButton.icon(
              onPressed:
                  (isWatering || _plant.isWateredToday) ? null : _waterNow,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2F6649),
                foregroundColor: Colors.white,
                disabledBackgroundColor: const Color(0xFFE7F0EA),
                disabledForegroundColor: const Color(0xFF2F6649),
                minimumSize: const Size.fromHeight(50),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              icon: isWatering
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: Colors.white,
                      ),
                    )
                  : Icon(
                      _plant.isWateredToday
                          ? Icons.check_circle_rounded
                          : Icons.water_drop_rounded,
                    ),
              label: Text(
                isWatering
                    ? 'Memperbarui Jadwal...'
                    : (_plant.isWateredToday
                        ? 'Sudah Disiram Hari Ini'
                        : 'Siram Sekarang'),
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 16),
            _sectionCard(
              title: 'Informasi & Jadwal Tanaman',
              icon: Icons.info_outline_rounded,
              child: Column(
                children: [
                  _infoRow('Nama Tanaman', _plant.namaTanaman),
                  _infoRow('Jenis Tanaman', _plant.jenisTanaman),
                  _infoRow(
                    'Tanggal Tanam',
                    DateUtilsWib.formatReadableDate(_plant.tanggalTanam),
                  ),
                  _infoRow(
                    'Interval Siram',
                    'Setiap ${_plant.intervalSiramHari} hari',
                  ),
                  _infoRow(
                    'Terakhir Disiram',
                    DateUtilsWib.formatReadableDate(_plant.terakhirDisiram),
                  ),
                  _infoRow(
                    'Jadwal Berikutnya',
                    DateUtilsWib.formatReadableDate(
                      _plant.jadwalSiramBerikutnya,
                    ),
                  ),
                  _infoRow('Kondisi', _plant.kondisiTanaman),
                  _infoRow(
                    'Catatan',
                    (_plant.catatanPerawatan ?? '').trim().isNotEmpty
                        ? _plant.catatanPerawatan!
                        : '-',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _sectionCard(
              title: 'Connect Google Calendar',
              icon: Icons.calendar_month_rounded,
              trailing: hasSyncedCal
                  ? _pill(
                      'Tersinkron',
                      const Color(0xFFE7F0EA),
                      const Color(0xFF2F6649),
                    )
                  : null,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Simpan pengingat berulang pukul 07.00 WIB setiap ${_plant.intervalSiramHari} hari ke Google Calendar agar tidak terlewat.',
                    style: const TextStyle(
                      fontSize: 13,
                      color: Color(0xFF5F6B64),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.tonalIcon(
                          onPressed: _openInstantGoogleCalendar,
                          style: FilledButton.styleFrom(
                            backgroundColor: const Color(0xFFE7F0EA),
                            foregroundColor: const Color(0xFF2F6649),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.open_in_new_rounded, size: 17),
                          label: const Text('Tambah ke Kalender'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed:
                              _isSyncingCalendar ? null : _syncGoogleCalendarApi,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF2F6649),
                            side: const BorderSide(color: Color(0xFF2F6649)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: _isSyncingCalendar
                              ? const SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.sync_rounded, size: 17),
                          label: const Text('Sync API'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _sectionCard(
              title: 'Rekomendasi Perawatan Tumbuhan',
              icon: Icons.spa_rounded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF1F6F3),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      rec.ringkasan,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF2F6649),
                        height: 1.4,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  _careTipRow(Icons.wb_sunny_outlined, 'Pencahayaan', rec.cahaya),
                  _careTipRow(
                    Icons.water_drop_outlined,
                    'Penyiraman (saran tiap ${rec.intervalSaranHari} hari)',
                    rec.penyiraman,
                  ),
                  _careTipRow(Icons.eco_outlined, 'Pemupukan', rec.pemupukan),
                  _careTipRow(
                    Icons.grass_outlined,
                    'Media Tanam',
                    rec.mediaTanam,
                  ),
                  _careTipRow(
                    Icons.health_and_safety_outlined,
                    'Penanganan Kondisi (${_plant.kondisiTanaman})',
                    rec.penangananKondisi,
                  ),
                  if (rec.checklist.isNotEmpty) ...[
                    const Divider(height: 22),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Checklist Perawatan Interaktif',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1E2822),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE7F0EA),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '${_checkedSteps.where((i) => i < rec.checklist.length).length}/${rec.checklist.length} selesai',
                            style: const TextStyle(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF2F6649),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ...List.generate(rec.checklist.length, (idx) {
                      final checked = _checkedSteps.contains(idx);
                      return CheckboxListTile(
                        value: checked,
                        onChanged: (_) => _toggleStep(idx),
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        activeColor: const Color(0xFF2F6649),
                        controlAffinity: ListTileControlAffinity.leading,
                        title: Text(
                          rec.checklist[idx],
                          style: TextStyle(
                            fontSize: 13,
                            decoration:
                                checked ? TextDecoration.lineThrough : null,
                            color: checked
                                ? const Color(0xFF8C9790)
                                : const Color(0xFF1E2822),
                          ),
                        ),
                      );
                    }),
                    if (_checkedSteps
                            .where((i) => i < rec.checklist.length)
                            .length ==
                        rec.checklist.length) ...[
                      const SizedBox(height: 8),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEAF4EE),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: const Color(0xFF2F6649).withValues(alpha: 0.25),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.task_alt_rounded,
                                  size: 18,
                                  color: Color(0xFF2F6649),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _plant.kondisiTanaman != 'Sehat'
                                        ? 'Semua langkah selesai! Jika daun/tunas sudah segar, ubah kondisi jadi Sehat.'
                                        : 'Perawatan rutin selesai! Reset checklist untuk siklus berikutnya.',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF2F6649),
                                      height: 1.35,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_plant.kondisiTanaman != 'Sehat')
                              FilledButton.icon(
                                onPressed:
                                    _isUpdatingCondition ? null : _markAsHealthy,
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF2F6649),
                                  foregroundColor: Colors.white,
                                  minimumSize: const Size.fromHeight(38),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: _isUpdatingCondition
                                    ? const SizedBox(
                                        width: 15,
                                        height: 15,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.check_circle_outline_rounded,
                                        size: 17,
                                      ),
                                label: Text(
                                  _isUpdatingCondition
                                      ? 'Menyimpan...'
                                      : 'Tandai Sudah Sehat',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              )
                            else
                              OutlinedButton.icon(
                                onPressed: _resetChecklist,
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: const Color(0xFF2F6649),
                                  side: const BorderSide(
                                    color: Color(0xFF2F6649),
                                  ),
                                  minimumSize: const Size.fromHeight(36),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                icon: const Icon(Icons.refresh_rounded, size: 16),
                                label: const Text(
                                  'Reset Checklist',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).pop();
                            widget.onAskAiForPlant(_plant);
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF2F6649),
                            side: const BorderSide(color: Color(0xFF2F6649)),
                            minimumSize: const Size.fromHeight(44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.auto_awesome_rounded, size: 18),
                          label: const Text('Tanya AI'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _copyCareSummary(rec),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF1E2822),
                            side: const BorderSide(color: Color(0xFFDCE2DD)),
                            minimumSize: const Size.fromHeight(44),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          icon: const Icon(Icons.copy_rounded, size: 17),
                          label: const Text('Salin Panduan'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyCareSummary(CareRecommendation rec) async {
    final text =
        'Panduan Perawatan ${_plant.namaTanaman} (${_plant.jenisTanaman})\n'
        'Kondisi: ${_plant.kondisiTanaman}\n'
        'Jadwal siram berikutnya: ${DateUtilsWib.formatReadableDate(_plant.jadwalSiramBerikutnya)}\n\n'
        '• Cahaya: ${rec.cahaya}\n'
        '• Penyiraman: ${rec.penyiraman}\n'
        '• Pemupukan: ${rec.pemupukan}\n'
        '• Media Tanam: ${rec.mediaTanam}\n'
        '• Penanganan: ${rec.penangananKondisi}';
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Panduan perawatan disalin ke clipboard.'),
        backgroundColor: Color(0xFF2F6649),
      ),
    );
  }

  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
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
          Row(
            children: [
              Icon(icon, size: 19, color: const Color(0xFF2F6649)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E2822),
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 132,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF5F6B64),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF1E2822),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _careTipRow(IconData icon, String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30,
            height: 30,
            decoration: BoxDecoration(
              color: const Color(0xFFE7F0EA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 16, color: const Color(0xFF2F6649)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF1E2822),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  desc,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF5F6B64),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String label, Color bg, Color fg) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: fg,
        ),
      ),
    );
  }
}
