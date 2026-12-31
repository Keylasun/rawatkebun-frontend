import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_config.dart';
import '../models/user_model.dart';

class AuthManager {
  static const _keyToken = 'auth_jwt_token';
  static const _keyUser = 'auth_user_json';
  static const _keyBaseUrl = 'custom_api_base_url';
  static const _keyGoogleEmail = 'google_calendar_email';
  static const _keyChecklistPrefix = 'plant_care_checklist_';
  static const _keyOnboardingSeen = 'has_seen_onboarding_guide';

  Future<void> saveSession(String token, UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, token);
    await prefs.setString(_keyUser, jsonEncode(user.toJson()));
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken);
    if (token == null || token.trim().isEmpty) return null;
    return token;
  }

  Future<UserModel?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_keyUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      return UserModel.fromJson(map);
    } catch (_) {
      return null;
    }
  }

  Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyToken);
    await prefs.remove(_keyUser);
  }

  Future<String> getEffectiveBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final custom = prefs.getString(_keyBaseUrl);
    if (custom != null && custom.trim().isNotEmpty) {
      return custom.trim().replaceAll(RegExp(r'/$'), '');
    }
    return AppConfig.defaultBaseUrl;
  }

  Future<void> setCustomBaseUrl(String? url) async {
    final prefs = await SharedPreferences.getInstance();
    final cleaned = url?.trim().replaceAll(RegExp(r'/$'), '') ?? '';
    if (cleaned.isEmpty) {
      await prefs.remove(_keyBaseUrl);
    } else {
      await prefs.setString(_keyBaseUrl, cleaned);
    }
  }

  Future<void> saveGoogleCalendarEmail(String? email) async {
    final prefs = await SharedPreferences.getInstance();
    if (email == null || email.trim().isEmpty) {
      await prefs.remove(_keyGoogleEmail);
    } else {
      await prefs.setString(_keyGoogleEmail, email.trim());
    }
  }

  Future<String?> getGoogleCalendarEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyGoogleEmail);
  }

  Future<Set<int>> getCheckedCareSteps(int plantId) async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('$_keyChecklistPrefix$plantId') ?? [];
    return list.map(int.tryParse).whereType<int>().toSet();
  }

  Future<void> saveCheckedCareSteps(int plantId, Set<int> indices) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      '$_keyChecklistPrefix$plantId',
      indices.map((e) => e.toString()).toList(),
    );
  }

  Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_keyOnboardingSeen) ?? false;
  }

  Future<void> setOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboardingSeen, true);
  }
}
