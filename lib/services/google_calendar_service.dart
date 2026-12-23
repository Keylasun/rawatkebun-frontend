import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:url_launcher/url_launcher.dart';
import '../config/app_config.dart';
import '../models/plant_model.dart';
import '../utils/date_utils_wib.dart';
import 'auth_manager.dart';

class GoogleCalendarSyncResult {
  const GoogleCalendarSyncResult({
    required this.success,
    required this.message,
    this.eventId,
    this.openedFallbackLink = false,
  });

  final bool success;
  final String message;
  final String? eventId;
  final bool openedFallbackLink;
}

class GoogleCalendarService {
  GoogleCalendarService({required this._authManager})
      : _googleSignIn = GoogleSignIn(
          scopes: const ['https://www.googleapis.com/auth/calendar.events'],
          serverClientId: AppConfig.googleServerClientId.isNotEmpty
              ? AppConfig.googleServerClientId
              : null,
        );

  final AuthManager _authManager;
  final GoogleSignIn _googleSignIn;
  final Dio _calendarDio = Dio(
    BaseOptions(
      baseUrl: 'https://www.googleapis.com/calendar/v3',
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  );

  Future<String?> getConnectedEmail() => _authManager.getGoogleCalendarEmail();

  Future<String?> connectGoogleAccount() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return null;
      await _authManager.saveGoogleCalendarEmail(account.email);
      return account.email;
    } on PlatformException catch (e) {
      throw Exception(
        'OAuth Google Sign-In belum dikonfigurasi pada project Firebase/GCP (${e.code}). '
        'Gunakan tombol "Buka di Google Calendar" yang langsung aktif tanpa setup OAuth.',
      );
    }
  }

  Future<void> disconnectGoogleAccount() async {
    try {
      await _googleSignIn.signOut();
    } catch (_) {}
    await _authManager.saveGoogleCalendarEmail(null);
  }

  /// Mode 1: Instant Google Calendar Deep Link (langsung bekerja tanpa OAuth setup)
  Future<bool> openInstantCalendarEvent(PlantModel plant) async {
    final targetDate =
        DateUtilsWib.parseApiDate(plant.jadwalSiramBerikutnya) ??
            DateUtilsWib.todayWib();

    // Format YYYYMMDDTHHMMSS (WIB 07:00 - 07:30)
    final y = targetDate.year.toString().padLeft(4, '0');
    final m = targetDate.month.toString().padLeft(2, '0');
    final d = targetDate.day.toString().padLeft(2, '0');
    final startStr = '$y$m${d}T070000';
    final endStr = '$y$m${d}T073000';

    final details =
        'Jadwal siram ${plant.namaTanaman} (${plant.jenisTanaman}) setiap ${plant.intervalSiramHari} hari.\n'
        'Kondisi: ${plant.kondisiTanaman}.\n'
        'Rekomendasi: ${plant.rekomendasiPerawatan.penyiraman}';

    final uri = Uri.https('calendar.google.com', '/calendar/render', {
      'action': 'TEMPLATE',
      'text': 'Siram ${plant.namaTanaman} (RawatKebun)',
      'dates': '$startStr/$endStr',
      'ctz': 'Asia/Jakarta',
      'details': details,
      'recur': 'RRULE:FREQ=DAILY;INTERVAL=${plant.intervalSiramHari}',
    });

    if (await canLaunchUrl(uri)) {
      return launchUrl(uri, mode: LaunchMode.externalApplication);
    }
    return false;
  }

  /// Mode 2: Sinkronisasi langsung via Google Calendar REST API (OAuth2 + Dio)
  Future<GoogleCalendarSyncResult> syncPlantEventViaApi(PlantModel plant) async {
    try {
      var account = _googleSignIn.currentUser ?? await _googleSignIn.signInSilently();
      account ??= await _googleSignIn.signIn();
      if (account == null) {
        return const GoogleCalendarSyncResult(
          success: false,
          message: 'Login Google dibatalkan.',
        );
      }

      await _authManager.saveGoogleCalendarEmail(account.email);
      final auth = await account.authentication;
      final accessToken = auth.accessToken;
      if (accessToken == null || accessToken.isEmpty) {
        return const GoogleCalendarSyncResult(
          success: false,
          message: 'Token akses Google Calendar tidak tersedia.',
        );
      }

      final targetDate =
          DateUtilsWib.parseApiDate(plant.jadwalSiramBerikutnya) ??
              DateUtilsWib.todayWib();
      final dateStr = DateUtilsWib.formatApiDate(targetDate);

      final eventPayload = {
        'summary': 'Siram ${plant.namaTanaman} (RawatKebun)',
        'description':
            'Jenis: ${plant.jenisTanaman}\nKondisi: ${plant.kondisiTanaman}\n'
            'Rekomendasi: ${plant.rekomendasiPerawatan.penyiraman}\n'
            'Catatan: ${plant.catatanPerawatan ?? '-'}',
        'start': {
          'dateTime': '${dateStr}T07:00:00+07:00',
          'timeZone': 'Asia/Jakarta',
        },
        'end': {
          'dateTime': '${dateStr}T07:30:00+07:00',
          'timeZone': 'Asia/Jakarta',
        },
        'recurrence': [
          'RRULE:FREQ=DAILY;INTERVAL=${plant.intervalSiramHari}',
        ],
        'reminders': {
          'useDefault': false,
          'overrides': [
            {'method': 'popup', 'minutes': 15},
          ],
        },
      };

      final existingId = plant.googleCalendarEventId;
      Response<Map<String, dynamic>> response;
      if (existingId != null && existingId.isNotEmpty) {
        response = await _calendarDio.put<Map<String, dynamic>>(
          '/calendars/primary/events/$existingId',
          data: eventPayload,
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
        );
      } else {
        response = await _calendarDio.post<Map<String, dynamic>>(
          '/calendars/primary/events',
          data: eventPayload,
          options: Options(headers: {'Authorization': 'Bearer $accessToken'}),
        );
      }

      final newEventId = response.data?['id'] as String?;
      return GoogleCalendarSyncResult(
        success: true,
        eventId: newEventId ?? existingId,
        message: 'Berhasil disinkronkan ke Google Calendar (${account.email}).',
      );
    } on PlatformException {
      // Fallback mulus ke Google Calendar App jika OAuth Client ID belum disetup di perangkat
      final opened = await openInstantCalendarEvent(plant);
      return GoogleCalendarSyncResult(
        success: opened,
        openedFallbackLink: opened,
        message: opened
            ? 'OAuth belum terhubung di GCP; membuka jadwal otomatis di Google Calendar.'
            : 'Gagal membuka Google Calendar.',
      );
    } on DioException catch (e) {
      return GoogleCalendarSyncResult(
        success: false,
        message:
            'Gagal sinkron ke Google Calendar API (${e.response?.statusCode ?? 'network error'}).',
      );
    } catch (e) {
      return GoogleCalendarSyncResult(
        success: false,
        message: 'Gagal sinkron Google Calendar: $e',
      );
    }
  }
}
