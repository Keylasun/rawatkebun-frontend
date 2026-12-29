import 'package:flutter_test/flutter_test.dart';
import 'package:rawatkebun/models/plant_model.dart';
import 'package:rawatkebun/utils/date_utils_wib.dart';

void main() {
  group('DateUtilsWib', () {
    test('formatApiDate and parseApiDate round-trip correctly', () {
      final date = DateTime(2026, 12, 29);
      final formatted = DateUtilsWib.formatApiDate(date);
      expect(formatted, '2026-12-29');

      final parsed = DateUtilsWib.parseApiDate(formatted);
      expect(parsed, DateTime(2026, 12, 29));
      expect(DateUtilsWib.parseApiDate('invalid'), isNull);
    });

    test('wateringStatusLabel returns expected Indonesian status', () {
      expect(DateUtilsWib.wateringStatusLabel(-2), 'Telat 2 hari');
      expect(DateUtilsWib.wateringStatusLabel(0), 'Siram hari ini');
      expect(DateUtilsWib.wateringStatusLabel(1), 'Siram besok');
      expect(DateUtilsWib.wateringStatusLabel(4), '4 hari lagi');
    });
  });

  group('PlantModel', () {
    test('parses JSON and falls back to default preset photo by jenis', () {
      final plant = PlantModel.fromJson({
        'id': 10,
        'user_id': 1,
        'nama_tanaman': 'Selada Keriting',
        'jenis_tanaman': 'Hidroponik',
        'tanggal_tanam': '2026-12-01',
        'interval_siram_hari': 2,
        'terakhir_disiram': '2026-12-28',
        'jadwal_siram_berikutnya': '2026-12-30',
        'selisih_hari': 1,
        'kondisi_tanaman': 'Sehat',
      });

      expect(plant.id, 10);
      expect(plant.namaTanaman, 'Selada Keriting');
      expect(plant.effectivePhoto, 'preset:hidroponik');
      expect(plant.rekomendasiPerawatan.checklist, isNotEmpty);
    });
  });
}
