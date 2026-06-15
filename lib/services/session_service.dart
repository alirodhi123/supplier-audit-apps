import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class PrefsService {
  static const _keySession = "odoo_session";
  static const _keyPassword = "odoo_password";
  final _secure = const FlutterSecureStorage();
  late SharedPreferences _prefs;
  final _storage = const FlutterSecureStorage();

  SharedPreferences get prefs => _prefs;

  Future<PrefsService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  // 🔥 TAMBAHKAN INI
  Future<void> clear() async {
    await _storage.deleteAll();
  }

  Future<void> saveOdooSession(Map<String, dynamic> json, String password) async {
    await _prefs.setString(_keySession, jsonEncode(json));
    await _secure.write(key: _keyPassword, value: password);
  }

  Map<String, dynamic>? getOdooSession() {
    final raw = _prefs.getString(_keySession);
    if (raw == null) return null;
    return jsonDecode(raw);
  }

  Future<String?> getPassword() => _secure.read(key: _keyPassword);

  Future<void> removeSession() async {
    await _prefs.remove(_keySession);
    await _secure.delete(key: _keyPassword);
  }

  void setHost(String host) {
    _prefs.setString("host", host);
  }

  String getHost() {
    return _prefs.getString("host") ?? "";
  }

  void setDb(String db) {
    _prefs.setString("db", db);
  }

  String getDb() {
    return _prefs.getString("db") ?? "";
  }

  void setUsername(String username) {
    _prefs.setString("username", username);
  }

  String getUsername() {
    return _prefs.getString("username") ?? "";
  }

  void setPass(String pass) {
    _prefs.setString("pass", pass);
  }

  String getPass() {
    return _prefs.getString("pass") ?? "";
  }

}
