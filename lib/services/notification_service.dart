import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/plant_model.dart';
import '../utils/date_utils_wib.dart';

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  bool _initialized = false;

  static const _channelId = 'rawatkebun_watering_channel';
  static const _channelName = 'Pengingat Siram Tanaman';
  static const _channelDesc =
      'Notifikasi jadwal penyiraman tanaman harian pukul 07.00 WIB.';

  Future<void> init() async {
    if (_initialized || kIsWeb) return;
    try {
      tz.initializeTimeZones();
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));

      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidInit);
      await _plugin.initialize(initSettings);

      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      await androidImpl?.requestNotificationsPermission();
      _initialized = true;
    } catch (_) {
      // Aman di lingkungan test/desktop tanpa platform channel
    }
  }

  Future<void> scheduleForPlant(PlantModel plant) async {
    if (kIsWeb) return;
    await init();
    if (!_initialized) return;

    try {
      await _plugin.cancel(plant.id);

      final nextDate = DateUtilsWib.parseApiDate(plant.jadwalSiramBerikutnya);
      if (nextDate == null) return;

      final jakarta = tz.getLocation('Asia/Jakarta');
      final now = tz.TZDateTime.now(jakarta);

      var scheduled = tz.TZDateTime(
        jakarta,
        nextDate.year,
        nextDate.month,
        nextDate.day,
        7,
        0,
      );

      String title = 'Waktunya Menyiram ${plant.namaTanaman}';
      String body =
          'Tanaman ${plant.jenisTanaman} milikmu terjadwal disiram hari ini.';

      if (scheduled.isBefore(now)) {
        final tomorrow = now.add(const Duration(days: 1));
        scheduled = tz.TZDateTime(
          jakarta,
          tomorrow.year,
          tomorrow.month,
          tomorrow.day,
          7,
          0,
        );
        title = 'Pengingat Terlambat: ${plant.namaTanaman}';
        body = 'Tanaman ini melewati jadwal siram. Yuk segera disiram!';
      }

      await _plugin.zonedSchedule(
        plant.id,
        title,
        body,
        scheduled,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            _channelId,
            _channelName,
            channelDescription: _channelDesc,
            importance: Importance.high,
            priority: Priority.high,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      // Hindari crash jika izin atau timezone belum tersedia
    }
  }

  Future<void> cancelForPlant(int plantId) async {
    if (kIsWeb) return;
    await init();
    if (!_initialized) return;
    try {
      await _plugin.cancel(plantId);
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    if (kIsWeb) return;
    await init();
    if (!_initialized) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }

  Future<void> scheduleTestNotification10s() async {
    if (kIsWeb) return;
    await init();
    if (!_initialized) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        channelDescription: _channelDesc,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );

    try {
      final jakarta = tz.getLocation('Asia/Jakarta');
      final scheduled =
          tz.TZDateTime.now(jakarta).add(const Duration(seconds: 10));

      await _plugin.zonedSchedule(
        99999,
        'Waktunya Menyiram Tanaman',
        'Jangan lupa cek dan siram tanamanmu hari ini agar tetap segar!',
        scheduled,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
    } catch (_) {
      try {
        await _plugin.show(
          99999,
          'Waktunya Menyiram Tanaman',
          'Jangan lupa cek dan siram tanamanmu hari ini agar tetap segar!',
          details,
        );
      } catch (_) {}
    }
  }
}
