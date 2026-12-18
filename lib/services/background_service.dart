import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:image/image.dart' as img;
import 'package:supplier_audit_apps/controllers/improvement_controller.dart';
import 'package:supplier_audit_apps/controllers/session_controller.dart';
import 'package:supplier_audit_apps/models/dashboard_audit_model.dart';
import 'package:supplier_audit_apps/odoo.dart';
import 'package:supplier_audit_apps/services/db_helper.dart';
import 'package:supplier_audit_apps/services/session_service.dart';
import 'package:supplier_audit_apps/widgets/custom_loading_dialog.dart';
import 'package:supplier_audit_apps/widgets/custom_snackbar.dart';

class BackgroundService {
  late OdooService odoo;
  final DBHelper db = DBHelper.instance;
  late AuditItem auditItem;

  /// 🔴 TAMBAH: status runtime
  static bool _running = false;

  BackgroundService(this.odoo);
  late int auditId;

  void init(OdooService service) {
    odoo = service;
  }

  int toInt(dynamic value) {
    if (value == null) return 0;

    if (value is int) return value;

    if (value is double) return value.toInt();

    return int.tryParse(value.toString()) ?? 0;
  }


  Future<int?> getActiveAuditId() async {
    final database = await db.database;

    final result = await database.query(
      'supplier_audit',
      where: 'is_active = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final id = result.first['id'] as int;
      print("✅ Audit aktif ditemukan: $id");
      return id;
    }

    print("❌ Tidak ada audit aktif");
    return null;
  }

  Future<int?> getActiveQuestId() async {
    final database = await db.database;

    final result = await database.query(
      'quest_line',
      where: 'is_active = ?',
      whereArgs: [1],
      limit: 1,
    );

    if (result.isNotEmpty) {
      final id = result.first['id'] as int;
      print("✅ Audit aktif ditemukan: $id");
      return id;
    }

    print("❌ Tidak ada audit aktif");
    return null;
  }

  Future<File> resizeImage(File file) async {
    final bytes = await file.readAsBytes();
    final image = img.decodeImage(bytes);

    if (image == null) return file;

    final resized = img.copyResize(
      image,
      width: 640,
    );

    final newFile = File(file.path)
      ..writeAsBytesSync(img.encodeJpg(resized, quality: 85));

    return newFile;
  }

  // ===============================
  // 🔴 TAMBAH: START SERVICE
  // ===============================
  Future<void> start() async {
    if (_running) return;
    _running = true;

    // simpan status ke storage
    final prefs = Get.find<PrefsService>();
    prefs.prefs.setBool('bg_service', true);

    print('🟢 [BG SERVICE] START');

    try {
      await syncDataOdooAllInput();
    } finally {
      // optional: auto stop setelah sync
      await stop();
    }
  }

  // ===============================
  // 🔴 TAMBAH: STOP SERVICE
  // ===============================
  Future<void> stop() async {
    if (!_running) return;

    _running = false;

    final prefs = Get.find<PrefsService>();
    prefs.prefs.setBool('bg_service', false);

    print('🔴 [BG SERVICE] STOP');
  }

  // ==============================
  // PROSES INSERT DATA ISSUES TO ODOO
  // ==============================
  Future<void> syncUnsyncedData() async {
    try {
      final database = await db.database;
     
      final auditId = await getActiveAuditId();


      // LOOPING ISSUE DARI SUPPLIER ID YANG DI PILIH / AKTIF
      final unsyncedHeaders = await database.query(
        "improvement_issue",
        where: "is_synced = ? AND supplier_audit_id = ?",
        whereArgs: [0, auditId],
      );

      if (unsyncedHeaders.isEmpty) {
        print("✅ Tidak ada data yang perlu disinkronkan");
        return;
      }

      print("📤 Menemukan ${unsyncedHeaders.length} data untuk dikirim ke Odoo...");

      List<Map<String, dynamic>> payloadList = [];
      List<int> localIds = [];

      for (final header in unsyncedHeaders) {
        String? imageBase64;

        // ambil id bawaan sqlite dari improvement_issue
        final int issuesId = toInt(header["id"]);
        final int idOdoo = toInt(header['id_odoo']);
        final String createdBy = header['created_by']?.toString() ?? '';
        final String issueList = header['issues']?.toString() ?? '';
        final String category = header['category']?.toString() ?? '';
        final String photoPath = header['photo_path']?.toString() ?? '';
        final int idIssuesLine = toInt(header["id_issues_line"]);
        final int idIssuesLaraLine = toInt(header["id_issues_lara_line"]);

        localIds.add(issuesId);

        // 🔥 Assign img dari photoPath
        dynamic img = photoPath;
        File? file;

        // 🔥 Ambil file dari path
        if (photoPath.isNotEmpty) {
          final f = File(photoPath);

          if (await f.exists()) {
            file = await resizeImage(f); // 🔥 resize disini
          } else {
            print("⚠️ File tidak ditemukan: $photoPath");
          }
        }


        // MAPPING KE PAYLOAD
        final record = {
            "header_id": auditId,
            "android_id": issuesId,
            "id_odoo": idOdoo,
            "id_issues_line": idIssuesLine,
            "id_issues_lara_line": idIssuesLaraLine,
            "created_by": createdBy,
            "issues": issueList,
            "category": category,
            "photo_path": file
        };

        payloadList.add(record);
      }

      print("📦 Payload dikirim ke LARAVEL:");
      print(payloadList);


      final mapping = await _sendToOdoo(payloadList);
      print("📦 ${mapping}");

      if (mapping == null) {
        print("⚠️ Gagal kirim ke Odoo");
        return;
      }

      for (final m in mapping) {
        try {
          final int androidId = toInt(m["android_id"]);
          final int odooId = toInt(m["odoo_id"]);
          final int idIssuesLine = toInt(m["id_issues_line"]);
          final int idIssuesLaraLine = toInt(m["id_issues_lara_line"]);

          if (idIssuesLaraLine == 0) {
            print("⚠️ Mapping tidak valid: $m");
            continue;
          }

          // UPDATE IMPROVEMENT_ISSUES
          await database.update(
            "improvement_issue",
            {
              "is_synced": 1,
              "id_issues_lara_line": idIssuesLaraLine,
            },
            where: "id = ?",
            whereArgs: [androidId],
          );

          print("✔️ Android ID $androidId → Id Issues Line $idIssuesLine");
        } catch (e) {
          print("❌ Gagal update mapping: $m");
          print(e);
          continue; // lanjut data lain
        }
      }

    } catch (e, s) {
      print(" Error sync data: $e");
      print(s);
    }
  }

  // ==============================
  // UPDATE IMPROVEMENT ISSUE
  // ==============================
  Future<void> syncUnsyncedDataUpdate() async {
    try {
      final database = await db.database;
      // int? auditId;
      
      
      // // CARI ID DASHBOARD YANG AKTIF
      // final args = Get.arguments;

      // if (args is AuditItem) {
      //   auditItem = args;
      //   auditId = auditItem.id;
      // }
      final auditId = await getActiveAuditId();

      // LOOpING ISSUE DARI SUPPLIER ID YANG DI PILIH / AKTIF
      final unsyncedHeaders = await database.query(
        "improvement_issue",
        where: "is_synced = ? AND supplier_audit_id = ?",
        whereArgs: [0, auditId],
      );

      if (unsyncedHeaders.isEmpty) {
        print("✅ Tidak ada data yang perlu disinkronkan");
        return;
      }

      print("📤 Menemukan ${unsyncedHeaders.length} data untuk dikirim ke Odoo...");

      List<Map<String, dynamic>> payloadList = [];
      List<int> localIds = [];

      for (final header in unsyncedHeaders) {
        String? imageBase64;

        // ambil id bawaan sqlite dari improvement_issue
        final int issuesId = toInt(header["id"]);
        final int idOdoo = toInt(header['id_odoo']);
        final String createdBy = header['created_by']?.toString() ?? '';
        final String issueList = header['issues']?.toString() ?? '';
        final String category = header['category']?.toString() ?? '';
        final String photoPath = header['photo_path']?.toString() ?? '';
        final int idIssuesLine = toInt(header["id_issues_line"]);
        final int idIssuesLaraLine = toInt(header["id_issues_lara_line"]);

        localIds.add(issuesId);

        // 🔥 Assign img dari photoPath
        dynamic img = photoPath;

        File? file;

        // 🔥 Ambil file dari path
        if (photoPath.isNotEmpty) {
          final f = File(photoPath);

          if (await f.exists()) {
            file = await resizeImage(f); // 🔥 resize disini
          } else {
            print("⚠️ File tidak ditemukan: $photoPath");
          }
        }


        // MAPPING KE PAYLOAD
        final record = {
            "header_id": auditId,
            "android_id": issuesId,
            "id_odoo": idOdoo,
            "id_issues_line": idIssuesLine,
            "id_issues_lara_line": idIssuesLaraLine,
            "created_by": createdBy,
            "issues": issueList,
            "category": category,
            "photo_path": file
        };

        payloadList.add(record);
      }

      print("📦 Payload update ke LARAVEL:");
      print(payloadList);


      final mapping = await _sendToOdooUpdate(payloadList);
      print("📦 ${mapping}");

      if (mapping == null) {
        print("⚠️ Gagal update ke Odoo");
        return;
      }

      for (final m in mapping) {
        try {
          final int androidId = toInt(m["android_id"]);
          final int odooId = toInt(m["odoo_id"]);
          final int idIssuesLine = toInt(m["id_issues_line"]);
          final int idIssuesLaraLine = toInt(m["id_issues_lara_line"]);

          if (idIssuesLaraLine == 0) {
            print("⚠️ Mapping tidak valid: $m");
            continue;
          }

          // UPDATE IMPROVEMENT_ISSUES
          await database.update(
            "improvement_issue",
            {
              "is_synced": 1,
              "id_issues_lara_line": idIssuesLaraLine,
            },
            where: "id = ?",
            whereArgs: [androidId],
          );

          print("✔️ Android ID $androidId → Id Issues Line $idIssuesLaraLine");
        } catch (e) {
          print("❌ Gagal update mapping: $m");
          print(e);
          continue; // lanjut data lain
        }
      }

      /// ⭐ TAMBAHKAN DISINI
      // await Get.find<ImprovementIssuesController>().fetchScanHistory();

    } catch (e, s) {
      print(" Error sync data: $e");
      print(s);
    }
  }

  // ============================
  // QUESTIONNAIRE
  // ============================
  Future<void> syncUnsyncedDataUpdateQuest() async {
    try {
      final database = await db.database;
      
      

      // CARI ID DASHBOARD YANG AKTIF
      // final args = Get.arguments;

      // if (args is AuditItem) {
      //   auditItem = args;
      //   auditId = auditItem.id;
      // }

      final auditId = await getActiveAuditId();
      final questId = await getActiveQuestId();

      if (auditId == null) {
        print("❌ auditId null — tidak bisa sync questionnaire");
        return;
      }
      if (questId == null) {
        print("❌ questId null — tidak bisa sync questionnaire");
        return;
      }
      

      // LOOPING QUESTIONNAIRE DARI SUPPLIER ID YANG DI PILIH / AKTIF
      // final unsyncedHeaders = await database.query(
      //   "quest_line",
      //   where: "id = ?",
      //   whereArgs: [questId],
      // );

      final unsyncedHeaders = await database.query(
        "quest_line",
        where: "is_synced = ? AND supplier_audit_id = ? AND photo_paths IS NOT NULL",
        whereArgs: [0, auditId],
      );

      if (unsyncedHeaders.isEmpty) {
        print("✅ Tidak ada data yang perlu disinkronkan");
        return;
      }

      print("📤 Menemukan questionnaire ${unsyncedHeaders.length} data untuk dikirim ke laravel...");

      List<Map<String, dynamic>> payloadList = [];
      List<int> localIds = [];

      for (final header in unsyncedHeaders) {
        String? imageBase64;

        // ambil id bawaan sqlite dari quest_line
        final int questsId = toInt(header["id"]);
        final int idOdoo = toInt(header['id_odoo']);
        // final String photoPath = header['photo_path']?.toString() ?? '';
        final int idQuestLine = toInt(header["id_quest_line"]);
        final int idQuestLaraLine = toInt(header["id_quest_lara_line"]);
        final String ketEvidence = header["ket_evidence"]?.toString() ?? '';

        localIds.add(questsId);

        // 🔥 Assign img dari photoPath
        // dynamic img = photoPath;
        // final bool isDeleted = photoPath.isEmpty;
        List<File> files = [];
        final raw = header["photo_paths"];

        List<String> paths = [];

        if (raw is String && raw.isNotEmpty) {
          paths = List<String>.from(jsonDecode(raw));
          paths = paths.toSet().toList();
          print("PATHS AFTER FIX: $paths");
        }

        final bool isDeleted = paths.isEmpty;

        // File? file;

        // 🔥 Ambil file dari path
        if (!isDeleted) {
          for (String path in paths) {
            final f = File(path);

            if (await f.exists()) {
              final resized = await resizeImage(f);
              files.add(resized);
            } else {
              print("⚠️ File tidak ditemukan: $path");
            }
          }
        }

        final quest = await database.query(
          "quest_line",
          where: "id = ?",
          whereArgs: [questsId],
        );

        

        if (!isDeleted && header["photo_paths"] != null) {
          final List paths = jsonDecode(header["photo_paths"] as String);

          for (String path in paths) {
            final f = File(path);

            if (await f.exists()) {
              final resized = await resizeImage(f);
              files.add(resized);
            } else {
              print("⚠️ File tidak ditemukan: $path");
            }
          }
          files = {
            for (var f in files) f.path: f
          }.values.toList();
        }

        // MAPPING KE PAYLOAD
        final record = {
          "header_id": auditId,
          "android_id": questsId,
          "id_odoo": idOdoo,
          "id_quest_line": idQuestLine,
          "id_quest_lara_line": idQuestLaraLine,
          "is_image_evidence": isDeleted ? 0 : 1,
          "photo_path": files,
          "ket_evidence": ketEvidence,
        };

        payloadList.add(record);
      }

      print("📦 Payload update questionnaire ke LARAVEL:");
      print(payloadList);


      final mapping = await _sendToOdooUpdateQuest(payloadList);
      print("📦 ${mapping}");

      if (mapping == null) {
        print("⚠️ Gagal update questionnaire ke Odoo");
        return;
      }

      for (final m in mapping) {
        try {
          final int androidId = toInt(m["android_id"]);
          final int odooId = toInt(m["odoo_id"]);
          final int idQuestLine = toInt(m["id_quest_line"]);
          final int idQuestLaraLine = toInt(m["id_quest_lara_line"]);
          final String ketEvidence = m["ket_evidence"]?.toString() ?? '';
          

          if (idQuestLaraLine == 0) {
            print("⚠️ Mapping tidak valid: $m");
            continue;
          }

          // UPDATE
          await database.update(
            "quest_line",
            {
              "is_synced": 1,
              "is_image_evidence": 1,
              "id_quest_lara_line": idQuestLaraLine,
            },
            where: "id = ?",
            whereArgs: [androidId],
          );

          print("✔️ Android ID $androidId → Id Questionnaire Line $idQuestLaraLine");
        } catch (e) {
          print("❌ Gagal update mapping: $m");
          print(e);
          continue; // lanjut data lain
        }
      }

      /// ⭐ TAMBAHKAN DISINI
      // await Get.find<ImprovementIssuesController>().fetchScanHistory();

    } catch (e, s) {
      print(" Error sync data: $e");
      print(s);
    }
  }

  // ==============================
  // PROSES INSERT DATA GENERAL TO LARAVEL
  // ==============================
  Future<void> syncUnsyncedDataGeneral() async {
    try {
      final database = await db.database;

      final auditId = await getActiveAuditId(); // ← pakai ini, bukan Get.arguments

      final unsyncedHeaders = await database.query(
        "general_issue",
        where: "is_synced = ? AND supplier_audit_id = ?",
        whereArgs: [0, auditId],
      );

      if (unsyncedHeaders.isEmpty) {
        print("✅ Tidak ada general issue yang perlu disinkronkan");
        return;
      }

      print("📤 Menemukan ${unsyncedHeaders.length} general issue untuk dikirim...");

      List<Map<String, dynamic>> payloadList = [];

      for (final header in unsyncedHeaders) {
        final int generalId         = toInt(header["id"]);
        final int idOdoo            = toInt(header['id_odoo']);
        final String createdBy      = header['created_by']?.toString() ?? '';
        final String keterangan     = header['keterangan']?.toString() ?? '';
        final String photoPath      = header['photo_path']?.toString() ?? '';
        final int idGeneralLaraLine = toInt(header["id_general_lara_line"]);

        File? file;

        if (photoPath.isNotEmpty) {
          final f = File(photoPath);
          if (await f.exists()) {
            file = await resizeImage(f);
          } else {
            print("⚠️ File tidak ditemukan: $photoPath");
          }
        }

        // Ambil id_lara dari supplier_audit
        final auditData = await database.query(
          'supplier_audit',
          where: 'id = ?',
          whereArgs: [auditId],
          limit: 1,
        );

        final int idLaraAudit = auditData.isNotEmpty 
            ? toInt(auditData.first['id_lara']) 
            : 0;

        final record = {
          "header_id"           : auditId,
          "android_id"          : generalId,
          "id_odoo"             : idLaraAudit,
          "id_general_lara_line": idGeneralLaraLine,
          "created_by"          : createdBy,
          "keterangan"          : keterangan,
          "photo_path"          : file,
        };

        payloadList.add(record);
      }

      print("📦 Payload general issue ke LARAVEL:");
      print(payloadList);

      final mapping = await _sendToOdooGeneral(payloadList);
      print("📦 $mapping");

      if (mapping == null) {
        print("⚠️ Gagal kirim general issue ke server");
        return;
      }

      for (final m in mapping) {
        try {
          final int androidId         = toInt(m["android_id"]);
          final int idGeneralLaraLine = toInt(m["id_general_lara_line"]);

          if (idGeneralLaraLine == 0) {
            print("⚠️ Mapping tidak valid: $m");
            continue;
          }

          await database.update(
            "general_issue",
            {
              "is_synced"           : 1,
              "id_general_lara_line": idGeneralLaraLine,
            },
            where: "id = ?",
            whereArgs: [androidId],
          );

          print("✔️ Android ID $androidId → Id General Lara Line $idGeneralLaraLine");

        } catch (e) {
          print("❌ Gagal update mapping: $m");
          print(e);
          continue;
        }
      }

    } catch (e, s) {
      print("❌ Error sync general issue: $e");
      print(s);
    }
  }

  // ==============================
  // UPDATE GENERAL
  // ==============================
  Future<void> syncUnsyncedDataUpdateGeneral() async {
    try {
      final database = await db.database;
      final auditId = await getActiveAuditId();

      // LOOPING GENERAL ISSUE DARI SUPPLIER ID YANG AKTIF
      final unsyncedHeaders = await database.query(
        "general_issue",
        where: "is_synced = ? AND supplier_audit_id = ?",
        whereArgs: [0, auditId],
      );

      if (unsyncedHeaders.isEmpty) {
        print("✅ Tidak ada general issue yang perlu disinkronkan");
        return;
      }

      print("📤 Menemukan ${unsyncedHeaders.length} general issue untuk dikirim...");

      List<Map<String, dynamic>> payloadList = [];
      List<int> localIds = [];

      for (final header in unsyncedHeaders) {

        final int generalId        = toInt(header["id"]);
        final int idOdoo           = toInt(header['id_odoo']);
        final String createdBy     = header['created_by']?.toString() ?? '';
        final String keterangan    = header['keterangan']?.toString() ?? '';
        final String photoPath     = header['photo_path']?.toString() ?? '';
        final int idGeneralLaraLine = toInt(header["id_general_lara_line"]);

        localIds.add(generalId);

        File? file;

        if (photoPath.isNotEmpty) {
          final f = File(photoPath);
          if (await f.exists()) {
            file = await resizeImage(f);
          } else {
            print("⚠️ File tidak ditemukan: $photoPath");
          }
        }

        // Ambil id_lara dari supplier_audit
        final auditData = await database.query(
          'supplier_audit',
          where: 'id = ?',
          whereArgs: [auditId],
          limit: 1,
        );

        final int idLaraAudit = auditData.isNotEmpty 
            ? toInt(auditData.first['id_lara']) 
            : 0;

        final record = {
          "header_id"           : auditId,
          "android_id"          : generalId,
          "id_odoo"             : idLaraAudit,
          "id_general_lara_line": idGeneralLaraLine,
          "created_by"          : createdBy,
          "keterangan"          : keterangan,
          "photo_path"          : file,
        };

        payloadList.add(record);
      }

      print("📦 Payload UPDATE general issue ke LARAVEL:");
      print(payloadList);

      final mapping = await _sendToOdooUpdateGeneral(payloadList);
      print("📦 $mapping");

      if (mapping == null) {
        print("⚠️ Gagal UPDATE general issue ke server");
        return;
      }

      for (final m in mapping) {
        try {
          final int androidId          = toInt(m["android_id"]);
          final int idGeneralLaraLine  = toInt(m["id_general_lara_line"]);

          if (idGeneralLaraLine == 0) {
            print("⚠️ Mapping tidak valid: $m");
            continue;
          }

          await database.update(
            "general_issue",
            {
              "is_synced"           : 1,
              "id_general_lara_line": idGeneralLaraLine,
            },
            where: "id = ?",
            whereArgs: [androidId],
          );

          print("✔️ Android ID $androidId → Id General Lara Line $idGeneralLaraLine");

        } catch (e) {
          print("❌ Gagal update mapping: $m");
          print(e);
          continue;
        }
      }

    } catch (e, s) {
      print("❌ Error sync general issue: $e");
      print(s);
    }
  }


  // ============================
  // IMPROVEMENT ISSUE
  // FUNGSI SEND TO LARAVEL
  // SETELAH DATA SUDAH DI MAPPING
  // ============================
  Future<List<Map<String, dynamic>>?> _sendToOdoo(List<Map<String, dynamic>> payloadList) async {
    try {
      final url = Uri.parse('https://audit.ati.co.id/api/sync-issue');

      var request = http.MultipartRequest('POST', url);

      List<Map<String, dynamic>> jsonData = [];

      print("📩 Response dari Odoo: $payloadList");

      for (var item in payloadList) {
        File? file = item['photo_path']; // 🔥 SESUAIKAN DI SINI
        String? filename;

        print("📦 PROCESS ID: ${item['android_id']}");
        print("📂 FILE DARI PAYLOAD: $file");

        // ✅ VALIDASI FILE
        if (file != null && await file.exists()) {
          filename = file.path.split('/').last;

          print("✅ FILE VALID: ${file.path}");

          request.files.add(
            await http.MultipartFile.fromPath(
              'file_${item['android_id']}',
              file.path,
              filename: filename,
            ),
          );
        } else {
          print("❌ FILE NULL / TIDAK ADA untuk ID ${item['android_id']}");
        }

        // ✅ JSON
        jsonData.add({
          "header_id": item['header_id'],
          "android_id": item['android_id'],
          "audit_supplier_id": item['id_odoo'],
          "id_issues_lara_line": item['id_issues_lara_line'],
          "issues": item['issues'],
          "category": item['category'],
          "created_by": item['created_by'],
          "filename": filename,
        });


        print("📤 JSON STRING:");
        print(const JsonEncoder.withIndent('  ').convert(jsonData));

      }
      

      // Jika error dari Odoo
      // ✅ Kirim JSON sebagai field
      request.fields['data'] = jsonEncode(jsonData);

      print("📤 JSON DATA: $jsonData");
      print("📤 TOTAL FILE DIKIRIM: ${request.files.length}");

      // 🔥 SEND MULTIPART
      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(streamedResponse);

      print("📩 Raw response: ${response.body}");

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result is Map && result['mapping'] is List) {
          final List list = result['mapping'];

          final mapping =
              list.map((e) => Map<String, dynamic>.from(e)).toList();

          print("🟢 Mapping diterima: $mapping");

          int success = 0;
          int failed = 0;

          for (var m in mapping) {
            if (m['status'] == 'success') {
              success++;
            } else {
              failed++;
              SnackbarHelper.showError(
                "⚠️ ID ${m['android_id']} gagal: ${m['message'] ?? 'Unknown'}",
              );
            }
          }

          if (failed == 0) {
            SnackbarHelper.showSuccess("Sync sukses ($success data)");
          } else {
            SnackbarHelper.showError("$success sukses, $failed gagal");
          }

          return mapping;
        }

        SnackbarHelper.showError("Format response tidak sesuai");
        return null;
      } else {
        SnackbarHelper.showError("HTTP Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("❌ Error kirim ke Laravel: $e");
      return null;
    }
  }

  // ============================
  // IMPROVEMENT ISSUE
  // FUNGSI UPDATE TO LARAVEL
  // SETELAH DATA SUDAH DI MAPPING
  // ============================
  Future<List<Map<String, dynamic>>?> _sendToOdooUpdate(List<Map<String, dynamic>> payloadList) async {
    try {
      final url = Uri.parse('https://audit.ati.co.id/api/sync-issue');

      var request = http.MultipartRequest('POST', url);

      List<Map<String, dynamic>> jsonData = [];

      print("📩 Response dari Odoo: $payloadList");

      for (var item in payloadList) {
        File? file = item['photo_path']; // 🔥 SESUAIKAN DI SINI
        String? filename;

        print("📦 PROCESS ID: ${item['android_id']}");
        print("📂 FILE DARI PAYLOAD: $file");

        // ✅ VALIDASI FILE
        if (file != null && await file.exists()) {
          filename = file.path.split('/').last;

          print("✅ FILE VALID: ${file.path}");

          request.files.add(
            await http.MultipartFile.fromPath(
              'file_${item['android_id']}',
              file.path,
              filename: filename,
            ),
          );
        } else {
          print("❌ FILE NULL / TIDAK ADA untuk ID ${item['android_id']}");
        }

        // ✅ JSON
        jsonData.add({
          "header_id": item['header_id'],
          "android_id": item['android_id'],
          "audit_supplier_id": item['id_odoo'],
          "id_issues_lara_line": item['id_issues_lara_line'],
          "issues": item['issues'],
          "category": item['category'],
          "created_by": item['created_by'],
          "filename": filename,
        });


        print("📤 JSON STRING:");
        print(const JsonEncoder.withIndent('  ').convert(jsonData));

      }
      // Jika error dari Odoo
      // ✅ Kirim JSON sebagai field
      request.fields['data'] = jsonEncode(jsonData);

      print("📤 JSON DATA: $jsonData");
      print("📤 TOTAL FILE DIKIRIM: ${request.files.length}");

      // 🔥 SEND MULTIPART
      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(streamedResponse);

      print("📩 Raw response: ${response.body}");

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result is Map && result['mapping'] is List) {
          final List list = result['mapping'];

          final mapping =
              list.map((e) => Map<String, dynamic>.from(e)).toList();

          print("🟢 Mapping diterima: $mapping");

          int success = 0;
          int failed = 0;

          for (var m in mapping) {
            if (m['status'] == 'success') {
              success++;
            } else {
              failed++;
              SnackbarHelper.showError(
                "⚠️ ID ${m['android_id']} gagal: ${m['message'] ?? 'Unknown'}",
              );
            }
          }

          if (failed == 0) {
            SnackbarHelper.showSuccess("Sync sukses ($success data)");
          } else {
            SnackbarHelper.showError("$success sukses, $failed gagal");
          }

          return mapping;
        }

        SnackbarHelper.showError("Format response tidak sesuai");
        return null;
      } else {
        SnackbarHelper.showError("HTTP Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("❌ Error kirim ke Laravel: $e");
      return null;
    }
  }

  // ============================
  // QUESTIONNAIRE
  // FUNGSI UPDATE TO LARAVEL
  // SETELAH DATA SUDAH DI MAPPING
  // ============================
  Future<List<Map<String, dynamic>>?> _sendToOdooUpdateQuest(
    List<Map<String, dynamic>> payloadList) async {
    try {
      print("🔥 MASUK sendToOdooUpdateQuest");
      final url = Uri.parse('https://audit.ati.co.id/api/sync-quest');

      var request = http.MultipartRequest('POST', url);

      List<Map<String, dynamic>> jsonData = [];

      for (var item in payloadList) {
        // File? file = item['photo_path']; // 🔥 SESUAIKAN DI SINI
        List<File>? files = item['photo_path'];
        files = files?.toSet().toList();

        final bool isDelete = item['is_image_evidence'] == 0;
        String? filename;

        print("📦 PROCESS ID: ${item['android_id']}");
        print("📂 FILE DARI PAYLOAD: $files");

        // ✅ VALIDASI FILE
        if (!isDelete && files != null && files.isNotEmpty) {
          for (int i = 0; i < files.length; i++) {
            final file = files[i];

            if (await file.exists()) {
              final filename = file.path.split('/').last;

              request.files.add(
                await http.MultipartFile.fromPath(
                  'file_${item['android_id']}_$i', // 🔥 UNIQUE KEY
                  file.path,
                  filename: filename,
                ),
              );
            }
          }
        }

        // ✅ JSON TANPA FILE
        jsonData.add({
          "header_id": item['header_id'],
          "android_id": item['android_id'],
          "id_odoo": item['id_odoo'],
          "id_quest_line": item['id_quest_line'],
          "id_quest_lara_line": item['id_quest_lara_line'],
          "is_image_evidence": item['is_image_evidence'],
          "filename": files?.map((e) => e.path.split('/').last).toList(),
          "is_delete": isDelete ? 1 : 0,
          "ket_evidence": item['ket_evidence'] ?? "",
        });
      }

      // ✅ Kirim JSON sebagai field
      request.fields['data'] = jsonEncode(jsonData);

      print("📤 JSON DATA: $jsonData");
      print("📤 TOTAL FILE DIKIRIM: ${request.files.length}");

      // 🔥 SEND MULTIPART
      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(streamedResponse);

      print("📩 Raw response: ${response.body}");
      print("📩 STATUS CODE: ${response.statusCode}");
      if (response.statusCode != 200) {
        print("❌ HTTP ERROR");
      }

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result is Map && result['mapping'] is List) {
          final List list = result['mapping'];

          final mapping =
              list.map((e) => Map<String, dynamic>.from(e)).toList();

          print("🟢 Mapping diterima: $mapping");

          int success = 0;
          int failed = 0;

          for (var m in mapping) {
            if (m['status'] == 'success') {
              success++;
            } else {
              failed++;
              SnackbarHelper.showError(
                "⚠️ ID ${m['android_id']} gagal: ${m['message'] ?? 'Unknown'}",
              );
            }
          }

          if (failed == 0) {
            SnackbarHelper.showSuccess("Sync sukses ($success data)");
          } else {
            SnackbarHelper.showError("$success sukses, $failed gagal");
          }

          return mapping;
        }

        SnackbarHelper.showError("Format response tidak sesuai");
        return null;
      } else {
        SnackbarHelper.showError("HTTP Error: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("❌ Error kirim ke Laravel: $e");
      return null;
    }
  }

  // ============================
  // GENERAL ISSUE
  // FUNGSI SEND TO LARAVEL
  // SETELAH DATA SUDAH DI MAPPING
  // ============================
  Future<List<dynamic>?> _sendToOdooGeneral(
      List<Map<String, dynamic>> payloadList,
    ) async {
      try {
        final url = Uri.parse('https://audit.ati.co.id/api/sync-general');

        var request = http.MultipartRequest('POST', url);

        List<Map<String, dynamic>> jsonData = [];

        print("📩 Response dari Odoo: $payloadList");

        for (var item in payloadList) {
          File? file = item['photo_path'];
          String? filename;

          print("📦 PROCESS ID: ${item['android_id']}");
          print("📂 FILE DARI PAYLOAD: $file");

          // VALIDASI FILE
          if (file != null && await file.exists()) {
            filename = file.path.split('/').last;

            print("✅ FILE VALID: ${file.path}");

            request.files.add(
              await http.MultipartFile.fromPath(
                'file_${item['android_id']}',
                file.path,
                filename: filename,
              ),
            );
          } else {
            print("❌ FILE NULL / TIDAK ADA untuk ID ${item['android_id']}");
          }

          // JSON
          jsonData.add({
            "header_id"           : item['header_id'],
            "android_id"          : item['android_id'],
            "audit_supplier_id"   : item['id_odoo'],
            "id_general_lara_line": item['id_general_lara_line'],
            "keterangan"          : item['keterangan'],
            "created_by"          : item['created_by'],
            "filename"            : filename,
          });

          print("📤 JSON STRING:");
          print(const JsonEncoder.withIndent('  ').convert(jsonData));
        }

        // KIRIM JSON SEBAGAI FIELD
        request.fields['data'] = jsonEncode(jsonData);

        print("📤 JSON DATA: $jsonData");
        print("📤 TOTAL FILE DIKIRIM: ${request.files.length}");

        // SEND MULTIPART
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);

        print("📩 Raw response: ${response.body}");

        if (response.statusCode == 200) {
          final result = jsonDecode(response.body);

          if (result is Map && result['mapping'] is List) {
            final List list = result['mapping'];

            final mapping =
                list.map((e) => Map<String, dynamic>.from(e)).toList();

            print("🟢 Mapping diterima: $mapping");

            int success = 0;
            int failed = 0;

            for (var m in mapping) {
              if (m['status'] == 'success') {
                success++;
              } else {
                failed++;
                SnackbarHelper.showError(
                  "⚠️ ID ${m['android_id']} gagal: ${m['message'] ?? 'Unknown'}",
                );
              }
            }

            if (failed == 0) {
              SnackbarHelper.showSuccess("Sync sukses ($success data)");
            } else {
              SnackbarHelper.showError("$success sukses, $failed gagal");
            }

            return mapping;
          }

          SnackbarHelper.showError("Format response tidak sesuai");
          return null;
        } else {
          SnackbarHelper.showError("HTTP Error: ${response.statusCode}");
          return null;
        }

      } catch (e) {
        print("❌ Error kirim ke Laravel: $e");
        return null;
      }
    }

  // ============================
  // GENERAL
  // FUNGSI UPDATE TO LARAVEL
  // SETELAH DATA SUDAH DI MAPPING
  // ============================
  Future<List<dynamic>?> _sendToOdooUpdateGeneral(
    List<Map<String, dynamic>> payloadList,
  ) async {
    try {
      final url = Uri.parse('https://audit.ati.co.id/api/sync-general');

      var request = http.MultipartRequest('POST', url);

      List<Map<String, dynamic>> jsonData = [];

      print("📩 Response dari Odoo: $payloadList");

      for (var item in payloadList) {
        File? file = item['photo_path'];
        String? filename;

        print("📦 PROCESS ID: ${item['android_id']}");
        print("📂 FILE DARI PAYLOAD: $file");

        // VALIDASI FILE
        if (file != null && await file.exists()) {
          filename = file.path.split('/').last;

          print("✅ FILE VALID: ${file.path}");

          request.files.add(
            await http.MultipartFile.fromPath(
              'file_${item['android_id']}',
              file.path,
              filename: filename,
            ),
          );
        } else {
          print("❌ FILE NULL / TIDAK ADA untuk ID ${item['android_id']}");
        }

        // JSON
        jsonData.add({
          "header_id"           : item['header_id'],
          "android_id"          : item['android_id'],
          "audit_supplier_id"   : item['id_odoo'],
          "id_general_lara_line": item['id_general_lara_line'],
          "keterangan"          : item['keterangan'],
          "created_by"          : item['created_by'],
          "filename"            : filename,
        });

        print("📤 JSON STRING:");
        print(const JsonEncoder.withIndent('  ').convert(jsonData));
      }

      // KIRIM JSON SEBAGAI FIELD
      request.fields['data'] = jsonEncode(jsonData);

      print("📤 JSON DATA: $jsonData");
      print("📤 TOTAL FILE DIKIRIM: ${request.files.length}");

      // SEND MULTIPART
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      print("📩 Raw response: ${response.body}");

      if (response.statusCode == 200) {
        final result = jsonDecode(response.body);

        if (result is Map && result['mapping'] is List) {
          final List list = result['mapping'];

          final mapping =
              list.map((e) => Map<String, dynamic>.from(e)).toList();

          print("🟢 Mapping diterima: $mapping");

          int success = 0;
          int failed = 0;

          for (var m in mapping) {
            if (m['status'] == 'success') {
              success++;
            } else {
              failed++;
              SnackbarHelper.showError(
                "⚠️ ID ${m['android_id']} gagal: ${m['message'] ?? 'Unknown'}",
              );
            }
          }

          if (failed == 0) {
            SnackbarHelper.showSuccess("Sync sukses ($success data)");
          } else {
            SnackbarHelper.showError("$success sukses, $failed gagal");
          }

          return mapping;
        }

        SnackbarHelper.showError("Format response tidak sesuai");
        return null;
      } else {
        SnackbarHelper.showError("HTTP Error: ${response.statusCode}");
        return null;
      }

    } catch (e) {
      print("❌ Error kirim ke Laravel: $e");
      return null;
    }
  }

  // ==============================
  // PROSES SINKRONISASI DATA ODOO
  // ==============================
  Future<void> syncDataOdooAllInput() async {

    try{
      print(' [SYNC] Mulai proses sinkronisasi data audit supplier dari LARAVEL...');

      final now = DateTime.now();
      final dateLimit = now.subtract(const Duration(days: 1));
      // final factory = await odoo.getFactory(uid);

      // 🔹 GET API LARAVEL
      final res = await http.get(
        Uri.parse("https://audit.ati.co.id/api/audit-suppliers"),
      );

      if (res.statusCode != 200) {
        throw Exception("Failed load audit suppliers");
      }

      // PARSING JSON
      final jsonData = jsonDecode(res.body);
      List data = jsonData["data"];

      // final pretty = const JsonEncoder.withIndent('  ').convert(jsonDecode(res.body));
      // print('🧾 PRETTY JSON:\n$pretty');

      print('🟢 [SYNC] Berhasil ambil ${data.length} data dari LARAVEL.');

      

      if (res == null) {
        print('⚠️ [SYNC] Tidak ada data dari Laravel.');
        return;
      }

      

      // 🔹 Akses DB lokal
      final database = await db.database;
      final dbHelper = DBHelper.instance;
      print('💾 [SYNC] Database lokal siap.');

      // =========================================================
    // 🔥 STEP 1: DELETE DATA YANG SUDAH TIDAK ADA DI API
    // =========================================================

    final apiIds = data.map((e) => e['id']).toSet();

    final localData = await database.query('supplier_audit');
    final localIds = localData.map((e) => e['id_odoo']).toSet();

    final idsToDelete = localIds.difference(apiIds);

    print('🗑️ [SYNC] Data tidak ada di API: $idsToDelete');

    for (var id in idsToDelete) {
      // ambil id lokal
      final rows = await database.query(
        'supplier_audit',
        columns: ['id'],
        where: 'id_odoo = ?',
        whereArgs: [id],
      );

      if (rows.isNotEmpty) {
        final localId = rows.first['id'];

        await database.delete('auditors',
            where: 'supplier_audit_id = ?', whereArgs: [localId]);

        await database.delete('quest_line',
            where: 'supplier_audit_id = ?', whereArgs: [localId]);

        await database.delete('general_issue',
            where: 'supplier_audit_id = ?', whereArgs: [localId]);

        await database.delete('improvement_issue',
            where: 'supplier_audit_id = ?', whereArgs: [localId]);
      }

      await database.delete(
        'supplier_audit',
        where: 'id_odoo = ?',
        whereArgs: [id],
      );

      print("🗑️ Deleted id_odoo: $id (tidak ada di API)");
    }


      // 🔹 Loop data dari PORTAL
      int insertedCount = 0;

      for (var item in data) {

        final name = item['name'];
        final rawTanggal = item['tgl_audit'];
        final odooId = item['id']; // INI ADALAH LARA ID SEBENERNYA
        final state = item['state'];

        // =====================================================
        // ⚠️ PERUBAHAN: state != 'audit_day' TIDAK LAGI DI-DELETE.
        // Sekarang tetap di-UPDATE (treat seperti data biasa),
        // supaya child data (quest_line, general_issue, dst)
        // tidak ikut hilang dan tidak jadi orphan.
        // Kalau memang butuh perilaku berbeda untuk state ini
        // (misal: tandai non-aktif), bisa ditambahkan flag khusus
        // di updateAuditOnly / insert, bukan di-delete.
        // =====================================================
        
        // if (state != 'audit_day') {
        //   await database.delete(
        //     'supplier_audit',
        //     where: 'id_odoo = ?',
        //     whereArgs: [odooId],
        //   );

        //   print("🗑️ Hapus ${item['name']} karena state = $state");
        //   continue;
        // }

       
        // 🔹 Cek apakah sudah ada di lokal
        final existing = await database.query(
          'supplier_audit',
          where: 'name = ? AND id_odoo = ?',
          whereArgs: [name, odooId],
          limit: 1,
        );
        
        
        if (existing.isNotEmpty) {
          print('⚪ [SYNC] Sudah ada di lokal → UPDATE.');
          await updateAuditOnly(dbHelper, item);
          continue;
        }


        // 🔹 Insert audit supplier ke sqlite
        await database.insert('supplier_audit', {
          'tgl_audit': rawTanggal,
          'name': name,
          'id_odoo': odooId,
          'id_lara': item['id'],
          'seq_num': item['seq_num'],
          'vendor_no': item['vendor_no'],
          'vendor_name': item['vendor_name'],
          'state': item['state'],
          'penanggung_jawab_data': item['penanggung_jawab_data'],
          'alamat': item['alamat'],
          'telepon': item['telepon'],
          'email': item['email'],
          'contact_person': item['contact_person'],
          'produk_jasa': item['produk_jasa'],
          'total_karyawan': item['total_karyawan'],
          'perempuan': item['perempuan'],
          'laki': item['laki'],
          'is_sync': 1,
          'is_active': 0,
        });

        // 🔹 Ambil ID insert lokal
        final result = await database.rawQuery('SELECT last_insert_rowid() as id');
        final insertedId = result.first['id'] as int;
        print('🆔 [SYNC] Inserted audit_supplier ID: $insertedId (id_odoo: $odooId)');

        // 🔹 Insert Auditors 
        if (item['auditors'] != null && item['auditors'].isNotEmpty) {
          for (var q in item['auditors']) {
            await database.insert('auditors', {
              'supplier_audit_id': insertedId,
              'employee_name': q['employee_name'],
            });
          }
        }
        
        // 🔹 Insert Questionnaire 
        if (item['quest_line'] != null && item['quest_line'].isNotEmpty) {
          for (var q in item['quest_line']) {

            await database.insert('quest_line', {
              'supplier_audit_id': insertedId,
              'category_klausul_name': q['category_klausul_name'],
              'sub_klausul_indo': q['sub_klausul_indo'],
              'sub_klausul_eng': q['sub_klausul_eng'],
              'no_klausul': q['no_klausul'],
              'is_synced': q['is_synced'],
              'is_image_evidence': q['is_image_evidence'],
              'answer': q['answer'],
              'id_quest_line': q['id_quest_line'],
              'id_quest_lara_line': q['id'],
              'id_odoo': odooId,
              'id_lara': q['audit_supplier_id'],
              'is_category': q['is_category'],
              'ket_evidence': q['ket_evidence'] ?? '',
            });
          }
        }

        // 🔹 Insert General Issue
        
        if (item['general'] is List && item['general'].isNotEmpty) {

          for (var g in item['general']) {
            print('🔍 GENERAL ITEM: $g');
            await database.insert('general_issue', {
              'supplier_audit_id': insertedId,
              'keterangan': g['keterangan'] ?? '',
              'photo_path': g['photo_path'] ?? '',
              'id_odoo': odooId,
              'id_lara': g['id_lara'],
              'created_at': g['created_at'],
              'is_synced': g['is_synced'] ?? 0,
              'created_by': g['created_by'] ?? '',
              'id_general_lara_line': g['id'],
            });

            print('✅ Inserted general_issue');
          }
        }

        // // INSERT IMPROVEMENT
        // final improvementData = <Map<String, dynamic>>[];
        if (item['issues_line'] != null && item['issues_line'] is List) {
          for (var issue in item['issues_line']) {
            await database.insert('improvement_issue', {
              'supplier_audit_id': insertedId,
              'category': issue['category'],
              'issues': issue['issues'],
              'photo_path': issue['image_temuan'] ?? "",
              'id_odoo': odooId,
              'id_lara': issue['audit_supplier_id'],
              // 'created_at': DateTime.now().toIso8601String(),
              'is_synced': issue['is_synced'],
              'created_by': issue['created_by'],
              'id_issues_line': issue['id_issues_line'],
              'id_issues_lara_line': issue['id'],
            });
            print('✅ Inserted improvement_issue ID');
          }
        }

        insertedCount++;
        print('✅ [SYNC] Selesai sinkronisasi. Total data baru: $insertedCount.');
      }

    } catch (e, stack) {
      print(' [SYNC ERROR] Gagal sinkronisasi: $e');
      print('🧩 Stack trace:\n$stack');
      // lempar error ke atas
      throw Exception('SYNC_FAILED');
    }

  }

  // ==========================
  // UPDATE ID EXIST
  // ==========================
  Future<void> updateAuditOnly(
    DBHelper dbHelper,
    Map<String, dynamic> item,
  ) async {

    final odooId = item['id'];
    final rawTanggal = item['tgl_audit'];
    final name = item['name'];

    final db = await dbHelper.database;

    await db.transaction((txn) async {

      /// ================= GET LOCAL HEADER =================
      final existingHeader = await txn.query(
        'supplier_audit',
        where: 'id_odoo = ?',
        whereArgs: [odooId],
      );

      if (existingHeader.isEmpty) {
        print("❌ HEADER TIDAK DITEMUKAN id_odoo=$odooId");
        return;
      }

      final localId = existingHeader.first['id'] as int;

      /// ================= UPDATE HEADER =================
      await txn.update(
        'supplier_audit',
        {
          'tgl_audit': rawTanggal,
          'name': name,
          'seq_num': item['seq_num'],
          'vendor_no': item['vendor_no'],
          'vendor_name': item['vendor_name'],
          'state': item['state'],
          'penanggung_jawab_data': item['penanggung_jawab_data'],
          'alamat': item['alamat'],
          'telepon': item['telepon'],
          'email': item['email'],
          'contact_person': item['contact_person'],
          'produk_jasa': item['produk_jasa'],
          'total_karyawan': item['total_karyawan'],
          'perempuan': item['perempuan'],
          'laki': item['laki'],
          'is_sync': 1,
          'is_active': item['is_active'],
        },
        where: 'id = ?',
        whereArgs: [localId],
      );

      print("🟢 HEADER UPDATED localId=$name");

      // ▼▼▼▼▼▼▼▼▼▼ BAGIAN BARU DISISIPKAN DI SINI ▼▼▼▼▼▼▼▼▼▼
      /// ================= SYNC AUDITORS (DELETE + REINSERT) =================
      await txn.delete(
        'auditors',
        where: 'supplier_audit_id = ?',
        whereArgs: [localId],
      );

      if (item['auditors'] != null && item['auditors'].isNotEmpty) {
        for (var a in item['auditors']) {
          await txn.insert('auditors', {
            'supplier_audit_id': localId,
            'employee_name': a['employee_name'],
          });
        }
      }

      print("🟢 AUDITORS SYNCED (${item['auditors']?.length ?? 0} auditor)");
      // ▲▲▲▲▲▲▲▲▲▲ BAGIAN BARU SELESAI ▲▲▲▲▲▲▲▲▲▲


      /// ================= UPDATE QUEST LINE =================
      if (item['quest_line'] != null) {
        print("🟡 QUEST UPDATED");
        for (var q in item['quest_line']) {

          final questId =
              int.tryParse(q['id'].toString()) ?? 0;

          final count = await txn.update(
            'quest_line',
            {
              'answer': q['answer'],
              'category_klausul_name': q['category_klausul_name'],
              'sub_klausul_indo': q['sub_klausul_indo'],
              'sub_klausul_eng': q['sub_klausul_eng'],
              'no_klausul': q['no_klausul'],
              'is_synced': q['is_synced'],
              'is_image_evidence': q['is_image_evidence'],
              'is_category': q['is_category'],
            },
            where: 'id_quest_lara_line = ?',
            whereArgs: [questId],
          );
          print("🛠️ UPDATE quest_id=$questId | affected=$count | answer=${q['answer']}");
        }
      }

      /// ================= UPDATE GENERAL ISSUE =================
      print("🟡 GENERAL ISSUE UPDATED");

      if (item['general'] is List) {
        for (var g in item['general']) {

          final generalId = int.tryParse(
            g['id'].toString()
          );

          if (generalId == null) {
            print('⚠️ SKIP: invalid id_general_lara_line');
            continue;
          }

          final affected = await txn.update(
            'general_issue',
            {
              'keterangan': g['keterangan'] ?? '',
              'photo_path': g['image_general'],
              'is_synced': g['is_synced'] ?? 0,
              'created_by': g['created_by'] ?? '',
            },
            where: 'id_general_lara_line = ?',
            whereArgs: [generalId],
          );

          print('🔄 UPDATED ROWS: $affected (id: $generalId)');
        }
      }
      
      

      /// ================= UPDATE IMPROVEMENT =================
      if (item['issues_line'] != null) {
        for (var issue in item['issues_line']) {

          final issueId =
              int.tryParse(issue['id'].toString()) ?? 0;

          

          await txn.update(
            'improvement_issue',
            {
              'issues': issue['issues'],
              'category': issue['category'],
              'is_synced': issue['is_synced'],
              'created_by': issue['created_by'],
            },
            where: 'id_issues_lara_line = ?',
            whereArgs: [issueId],
          );
          print("🛠️ UPDATE improvement_id=$issueId | affected=?? | issues=${issue['issues']}");
        }
      }

      print("🔵 IMPROVEMENT UPDATED");

    });

    print("🔥 UPDATE ONLY COMPLETE id_odoo=$odooId");
  }


}
