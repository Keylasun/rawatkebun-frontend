import '../utils/date_utils_wib.dart';

class CareRecommendation {
  const CareRecommendation({
    required this.ringkasan,
    required this.cahaya,
    required this.penyiraman,
    required this.pemupukan,
    required this.mediaTanam,
    required this.penangananKondisi,
    required this.intervalSaranHari,
    required this.checklist,
  });

  final String ringkasan;
  final String cahaya;
  final String penyiraman;
  final String pemupukan;
  final String mediaTanam;
  final String penangananKondisi;
  final int intervalSaranHari;
  final List<String> checklist;

  factory CareRecommendation.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const CareRecommendation(
        ringkasan: 'Pantau kelembapan media tanam dan pencahayaan secara berkala.',
        cahaya: 'Sesuaikan pencahayaan dengan jenis tanaman.',
        penyiraman: 'Siram secara teratur sesuai interval yang ditentukan.',
        pemupukan: 'Berikan pupuk berkala setiap 2–4 minggu.',
        mediaTanam: 'Gunakan media gembur dengan drainase yang baik.',
        penangananKondisi: 'Periksa daun dan batang secara rutin.',
        intervalSaranHari: 3,
        checklist: ['Cek kelembapan media', 'Periksa kondisi daun'],
      );
    }

    final rawChecklist = json['checklist'];
    final parsedChecklist = rawChecklist is List
        ? rawChecklist.map((e) => e.toString()).toList()
        : <String>[];

    return CareRecommendation(
      ringkasan: (json['ringkasan'] as String?) ?? '',
      cahaya: (json['cahaya'] as String?) ?? '',
      penyiraman: (json['penyiraman'] as String?) ?? '',
      pemupukan: (json['pemupukan'] as String?) ?? '',
      mediaTanam: (json['media_tanam'] as String?) ?? '',
      penangananKondisi: (json['penanganan_kondisi'] as String?) ?? '',
      intervalSaranHari: (json['interval_saran_hari'] as num?)?.toInt() ?? 3,
      checklist: parsedChecklist,
    );
  }
}

class PlantCatalogItem {
  const PlantCatalogItem({
    required this.nama,
    required this.jenisTanaman,
    required this.intervalSaranHari,
    required this.fotoPreset,
    required this.ringkasan,
  });

  final String nama;
  final String jenisTanaman;
  final int intervalSaranHari;
  final String fotoPreset;
  final String ringkasan;

  factory PlantCatalogItem.fromJson(Map<String, dynamic> json) {
    return PlantCatalogItem(
      nama: (json['nama'] as String?) ?? '',
      jenisTanaman: (json['jenis_tanaman'] as String?) ?? 'Indoor',
      intervalSaranHari: (json['interval_saran_hari'] as num?)?.toInt() ?? 3,
      fotoPreset: (json['foto_preset'] as String?) ?? 'preset:indoor',
      ringkasan: (json['ringkasan'] as String?) ?? '',
    );
  }
}

class PlantModel {
  const PlantModel({
    required this.id,
    required this.userId,
    required this.namaTanaman,
    required this.jenisTanaman,
    required this.tanggalTanam,
    required this.intervalSiramHari,
    required this.terakhirDisiram,
    required this.jadwalSiramBerikutnya,
    required this.selisihHari,
    required this.kondisiTanaman,
    required this.rekomendasiPerawatan,
    this.catatanPerawatan,
    this.fotoUrl,
    this.googleCalendarEventId,
  });

  final int id;
  final int userId;
  final String namaTanaman;
  final String jenisTanaman;
  final String tanggalTanam;
  final int intervalSiramHari;
  final String terakhirDisiram;
  final String jadwalSiramBerikutnya;
  final int selisihHari;
  final String kondisiTanaman;
  final String? catatanPerawatan;
  final String? fotoUrl;
  final String? googleCalendarEventId;
  final CareRecommendation rekomendasiPerawatan;

  String get effectivePhoto =>
      (fotoUrl != null && fotoUrl!.trim().isNotEmpty)
          ? fotoUrl!.trim()
          : defaultPresetForJenis(jenisTanaman);

  bool get isWateredToday {
    final last = DateUtilsWib.parseApiDate(terakhirDisiram);
    if (last == null) return false;
    final today = DateUtilsWib.todayWib();
    return last.year == today.year &&
        last.month == today.month &&
        last.day == today.day;
  }

  static String defaultPresetForJenis(String jenis) {
    switch (jenis) {
      case 'Outdoor':
        return 'preset:outdoor';
      case 'Hidroponik':
        return 'preset:hidroponik';
      default:
        return 'preset:indoor';
    }
  }

  factory PlantModel.fromJson(Map<String, dynamic> json) {
    return PlantModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      userId: (json['user_id'] as num?)?.toInt() ?? 0,
      namaTanaman: (json['nama_tanaman'] as String?) ?? '',
      jenisTanaman: (json['jenis_tanaman'] as String?) ?? 'Indoor',
      tanggalTanam: (json['tanggal_tanam'] as String?) ?? '',
      intervalSiramHari: (json['interval_siram_hari'] as num?)?.toInt() ?? 1,
      terakhirDisiram: (json['terakhir_disiram'] as String?) ?? '',
      jadwalSiramBerikutnya: (json['jadwal_siram_berikutnya'] as String?) ?? '',
      selisihHari: (json['selisih_hari'] as num?)?.toInt() ?? 0,
      kondisiTanaman: (json['kondisi_tanaman'] as String?) ?? 'Sehat',
      catatanPerawatan: json['catatan_perawatan'] as String?,
      fotoUrl: json['foto_url'] as String?,
      googleCalendarEventId: json['google_calendar_event_id'] as String?,
      rekomendasiPerawatan: CareRecommendation.fromJson(
        json['rekomendasi_perawatan'] as Map<String, dynamic>?,
      ),
    );
  }
}
