import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/store.dart';
import '../models/user.dart';

class StorageService {
  static const String _keyAccessibilityMode = 'wardis_accessibility_mode';
  static const String _keyAuthToken = 'wardis_auth_token';
  static const String _keyCurrentUser = 'wardis_current_user';
  static const String _keySellerStore = 'wardis_seller_store';
  static const String _keyCustomBaseUrl = 'wardis_custom_base_url';

  static SharedPreferences? _prefs;

  /// Inisialisasi SharedPreferences saat aplikasi dijalankan.
  static Future<void> init() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
    } catch (_) {
      // Aman di lingkungan widget_test jika channel belum tersedia
    }
  }

  static Future<SharedPreferences?> _getPrefs() async {
    if (_prefs != null) return _prefs;
    try {
      _prefs = await SharedPreferences.getInstance();
    } catch (_) {
      return null;
    }
    return _prefs;
  }

  // === 1. Mode Adaptive UI ===
  static Future<void> saveAccessibilityMode(String modeId) async {
    final prefs = await _getPrefs();
    await prefs?.setString(_keyAccessibilityMode, modeId);
  }

  static Future<String?> getAccessibilityMode() async {
    final prefs = await _getPrefs();
    return prefs?.getString(_keyAccessibilityMode);
  }

  // === 2. Sesi Autentikasi & Profil Toko ===
  static Future<void> saveSession({
    required String token,
    required UserModel user,
    StoreModel? store,
  }) async {
    final prefs = await _getPrefs();
    if (prefs == null) return;

    await prefs.setString(_keyAuthToken, token);
    await prefs.setString(_keyCurrentUser, jsonEncode(user.toJson()));
    if (store != null) {
      await prefs.setString(_keySellerStore, jsonEncode(store.toJson()));
    } else {
      await prefs.remove(_keySellerStore);
    }
  }

  static Future<void> saveSellerStore(StoreModel store) async {
    final prefs = await _getPrefs();
    await prefs?.setString(_keySellerStore, jsonEncode(store.toJson()));
  }

  static Future<String?> getToken() async {
    final prefs = await _getPrefs();
    return prefs?.getString(_keyAuthToken);
  }

  static Future<UserModel?> getSavedUser() async {
    final prefs = await _getPrefs();
    final raw = prefs?.getString(_keyCurrentUser);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      final token = prefs?.getString(_keyAuthToken);
      return UserModel.fromJson(decoded).copyWith(token: token);
    } catch (_) {
      return null;
    }
  }

  static Future<StoreModel?> getSavedStore() async {
    final prefs = await _getPrefs();
    final raw = prefs?.getString(_keySellerStore);
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return StoreModel.fromJson(decoded);
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearSession() async {
    final prefs = await _getPrefs();
    if (prefs == null) return;
    await prefs.remove(_keyAuthToken);
    await prefs.remove(_keyCurrentUser);
    await prefs.remove(_keySellerStore);
  }

  // === 3. Konfigurasi Alamat Server Custom ===
  static Future<void> saveCustomBaseUrl(String url) async {
    final prefs = await _getPrefs();
    if (prefs == null) return;
    if (url.trim().isEmpty) {
      await prefs.remove(_keyCustomBaseUrl);
    } else {
      await prefs.setString(_keyCustomBaseUrl, url.trim());
    }
  }

  static Future<String?> getCustomBaseUrl() async {
    final prefs = await _getPrefs();
    return prefs?.getString(_keyCustomBaseUrl);
  }
}
