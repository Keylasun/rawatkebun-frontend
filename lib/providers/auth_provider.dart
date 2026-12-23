import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';
import '../services/auth_manager.dart';
import '../services/google_calendar_service.dart';
import '../services/notification_service.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider({
    required this._apiService,
    required this._authManager,
    required this._calendarService,
  });

  final ApiService _apiService;
  final AuthManager _authManager;
  final GoogleCalendarService _calendarService;

  UserModel? _user;
  bool _isLoading = false;
  bool _isCheckingSession = true;
  String? _sessionExpiredMessage;
  String? _googleEmail;

  VoidCallback? onSessionCleared;

  UserModel? get user => _user;
  bool get isAuthenticated => _user != null;
  bool get isLoading => _isLoading;
  bool get isCheckingSession => _isCheckingSession;
  String? get sessionExpiredMessage => _sessionExpiredMessage;
  String? get googleEmail => _googleEmail;

  Future<void> tryAutoLogin() async {
    _isCheckingSession = true;
    notifyListeners();

    try {
      final token = await _authManager.getToken();
      final savedUser = await _authManager.getUser();
      _googleEmail = await _calendarService.getConnectedEmail();
      if (token != null && savedUser != null) {
        _user = savedUser;
      } else {
        _user = null;
      }
    } finally {
      _isCheckingSession = false;
      notifyListeners();
    }
  }

  Future<String?> login({
    required String identifier,
    required String password,
  }) async {
    _isLoading = true;
    _sessionExpiredMessage = null;
    notifyListeners();

    try {
      final resp = await _apiService.post(
        '/api/auth/login',
        isLoginEndpoint: true,
        data: {
          'identifier': identifier.trim(),
          'password': password,
        },
      );

      final data = resp['data'] as Map<String, dynamic>?;
      final token = data?['token'] as String?;
      final userJson = data?['user'] as Map<String, dynamic>?;
      if (token == null || userJson == null) {
        return 'Respons server tidak lengkap.';
      }

      final loggedUser = UserModel.fromJson(userJson);
      await _authManager.saveSession(token, loggedUser);
      _user = loggedUser;
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Gagal masuk. Periksa koneksi Anda dan coba lagi.';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<ApiException?> register({
    required String username,
    required String email,
    required String fullName,
    required String password,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _apiService.post(
        '/api/auth/register',
        data: {
          'username': username.trim(),
          'email': email.trim(),
          'full_name': fullName.trim(),
          'password': password,
        },
      );
      return null;
    } on ApiException catch (e) {
      return e;
    } catch (_) {
      return ApiException(message: 'Gagal mendaftar. Coba beberapa saat lagi.');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _authManager.clearSession();
    await NotificationService.instance.cancelAll();
    _user = null;
    _sessionExpiredMessage = null;
    onSessionCleared?.call();
    notifyListeners();
  }

  Future<void> handleUnauthorized() async {
    if (_user == null) return;
    await _authManager.clearSession();
    await NotificationService.instance.cancelAll();
    _user = null;
    _sessionExpiredMessage = 'Sesi Anda berakhir, silakan login kembali.';
    onSessionCleared?.call();
    notifyListeners();
  }

  void clearSessionExpiredMessage() {
    _sessionExpiredMessage = null;
  }

  Future<String?> connectGoogleCalendar() async {
    try {
      final email = await _calendarService.connectGoogleAccount();
      _googleEmail = email;
      notifyListeners();
      return email;
    } catch (e) {
      rethrow;
    }
  }

  Future<void> disconnectGoogleCalendar() async {
    await _calendarService.disconnectGoogleAccount();
    _googleEmail = null;
    notifyListeners();
  }

  Future<void> refreshGoogleEmail() async {
    _googleEmail = await _calendarService.getConnectedEmail();
    notifyListeners();
  }
}
