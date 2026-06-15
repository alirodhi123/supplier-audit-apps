import 'dart:convert';
import 'dart:math';
import 'package:http/http.dart' as http;
import 'package:retry/retry.dart';
import '../models/session_model.dart';

class OdooAuthException implements Exception {
  final String cause;
  OdooAuthException(this.cause);

  @override
  String toString() => cause;
}

class OdooService {
  final String host;
  final String db;
  final String? username;
  final String? password;
  final int? uid;
  final String? role;
  final String? namauser;

  const OdooService({
    required this.host,
    required this.db,
    this.username,
    this.password,
    this.uid,
    this.role,
    this.namauser,
  });

  factory OdooService.fromSession(SessionModel s) {
    return OdooService(
      host: s.host,
      db: s.db,
      username: s.username,
      password: s.password,
      uid: s.uid,
      role: s.role,
      namauser: s.namauser,
    );
  }

  OdooService copyWith({
    String? username,
    String? password,
    int? uid,
    String? role,
    String? namauser,
  }) {
    return OdooService(
      host: host,
      db: db,
      username: username ?? this.username,
      password: password ?? this.password,
      uid: uid ?? this.uid,
      role: role ?? this.role,
      namauser: namauser ?? this.namauser,
    );
  }

  Future<dynamic> _jsonRPC(String service, String method, List<dynamic> args) async {
    final url = Uri.parse("$host/jsonrpc");
    final data = jsonEncode({
      "jsonrpc": "2.0",
      "method": "call",
      "params": {"service": service, "method": method, "args": args},
      "id": Random().nextInt(1000000),
    });

    final headers = {
      "Content-Type": "application/json",
      "Connection": "Keep-Alive",
    };

    try {
      final res = await RetryOptions(maxAttempts: 3).retry(
        () => http.post(url, body: data, headers: headers).timeout(
              const Duration(seconds: 25),
            ),
      );
      return jsonDecode(res.body);
    } catch (e) {
      throw Exception("Odoo connection failed: $e");
    }
  }

  Future<OdooService> login() async {
    if (username == null || password == null) {
      throw Exception("Username & password must be set before login");
    }

    final res = await _jsonRPC("common", "login", [db, username, password]);

    if (res["result"] is! int) {
      throw OdooAuthException("Username / Password is Wrong");
    }

    final uid = res["result"] as int;
    return copyWith(uid: uid);
  }

  Future<dynamic> call(
    String model,
    String function,
    List<dynamic> args, {
    Map<String, dynamic>? kwargs,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200)); // ⬅️ Anti-spam Odoo worker
    if (uid == null || username == null || password == null) {
      throw Exception("You must be logged in before calling models");
    }

    final res = await _jsonRPC(
      "object",
      "execute_kw",
      [db, uid, password, model, function, args, kwargs ?? {}],
    );

    if (res.containsKey("error")) {
      throw Exception(res["error"]["data"]["message"]);
    }

    return res["result"];
  }

  /// Ambil data dari Odoo
  Future<List<Map<String, dynamic>>> fetchRecords({
    required String model,
    List<dynamic> domain = const [],
    List<String> fields = const [],
    int limit = 0,
    int offset = 0,
    String order = "",
  }) async {
    final kwargs = {
      "fields": fields,
      if (limit > 0) "limit": limit,
      if (offset > 0) "offset": offset,
      if (order.isNotEmpty) "order": order,
    };

    final result = await call(
      model,
      "search_read",
      [domain],
      kwargs: kwargs,
    );

    if (result is List) {
      return List<Map<String, dynamic>>.from(result);
    } else {
      return [];
    }
  }


    Future<String?> getGroupRole(int uid) async {
      try {
        final result = await call(
          "sis.sanitasi.insect",                // nama model di odoo
          "get_groups_role",          // nama method di odoo
          [
            
              [
                {"iduser": uid},   // data list of dict
              ],   // data yang dikirim sesuai format function kamu
                  
          ],
        );

        if (result is String && result.isNotEmpty) {
          return result;
        }
        return null;
      } catch (e) {
        print("❌ Error getGroupRole: $e");
        return null;
      }
    }

    Future<String?> getNamaUser(int uid) async {
      try {
        final result = await call(
          "sis.sanitasi.insect",                // nama model di odoo
          "get_nama_user",          // nama method di odoo
          [
            
              [
                {"iduser": uid},   // data list of dict
              ],   // data yang dikirim sesuai format function kamu
                  
          ],
        );

        if (result is String && result.isNotEmpty) {
          return result;
        }
        return null;
      } catch (e) {
        print("❌ Error getNamaUser: $e");
        return null;
      }
    }

    Future<String?> getFactory(int uid) async {
      try {
        final result = await call(
          "sis.sanitasi.insect",                // nama model di odoo
          "get_factory",          // nama method di odoo
          [
            
              [
                {"iduser": uid},   // data list of dict
              ],   // data yang dikirim sesuai format function kamu
                  
          ],
        );

        if (result is String && result.isNotEmpty) {
          return result;
        }
        return null;
      } catch (e) {
        print("❌ Error Factory: $e");
        return null;
      }
    }




}
