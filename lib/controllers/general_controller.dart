import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supplier_audit_apps/controllers/dashboard_controller.dart';
import 'package:supplier_audit_apps/models/dashboard_audit_model.dart';
import 'package:supplier_audit_apps/odoo.dart';
import 'package:supplier_audit_apps/services/background_service.dart';
import 'package:supplier_audit_apps/services/db_helper.dart';
import 'package:supplier_audit_apps/services/session_service.dart';
import 'package:supplier_audit_apps/models/general_model.dart';
import 'package:supplier_audit_apps/widgets/custom_snackbar.dart';
import 'package:supplier_audit_apps/widgets/widgets_general/custom_delete_general_issues.dart';
import 'package:supplier_audit_apps/widgets/widgets_general/custom_view_general_issues.dart';


// ===============================
// CONTROLLER
// ===============================
class GeneralIssueController extends GetxController {

  late OdooService odoo;
  late AuditItem auditItem;
  GeneralIssueItem? editingIssue;
  final generalList = <GeneralIssueItem>[].obs;
  final isLoading = false.obs;
  // Tambahkan property ini
  late final BackgroundService backgroundService;
  final keteranganController = TextEditingController();
  XFile? imageFile;
  bool _isSubmitting = false;
  String username = '';
  int? auditId;
  Uint8List? editedImageTemp;

  @override
  Future<void> onInit() async {
    super.onInit();

    final args = Get.arguments;

    // Inisialisasi background service
    try {
      odoo = Get.find<OdooService>();
      backgroundService = BackgroundService(odoo);
      print("🔧 BackgroundService initialized");
    } catch (e) {
      print("❌ OdooService belum tersedia di GetX: $e");
    }
    

    if (args is AuditItem) {
      auditItem = args;
      auditId = auditItem.id;
    } else {
      print("⚠️ No AuditItem passed!");
    }

    await loadGeneralIssues(); // ← ganti dari fetchGeneralIssues
  }

  Future<void> loadGeneralIssues() async {
    final db = await DBHelper.instance.database;

    final result = await db.query(
      'general_issue',
      where: 'supplier_audit_id = ?',
      whereArgs: [auditItem.id],
    );

    final mapped = result.map((e) => GeneralIssueItem(
      id: e['id'] as int?,
      supplierAuditId: e['supplier_audit_id'] as int? ?? 0,
      keterangan: e['keterangan']?.toString() ?? '',
      photoPath: e['photo_path']?.toString() ?? '',
      idOdoo: e['id_odoo'] as int?,
      idLara: e['id_lara'] as int?,
      createdAt: e['created_at'] != null
          ? DateTime.tryParse(e['created_at'].toString())
          : null,
      isSynced: e['is_synced'] as int? ?? 0,
      createdBy: e['created_by']?.toString() ?? '',
      idGeneralLaraLine: e['id_general_lara_line'] as int?,
    )).toList();

    generalList.assignAll(mapped);
    print("✅ Loaded ${mapped.length} general issues for supplierAuditId: ${auditItem.id}");
  }


  // ===============================
  // VIEW ITEM
  // ===============================
  Future<void> viewItem(GeneralIssueItem item) async {
    await Get.dialog(
      ViewGeneralIssueDialog(issue: item),
      barrierDismissible: false,
    );
  }

  // ===============================
  // ADD ITEM
  // ===============================
  Future<void> submitGeneralIssue(
    BuildContext context, {
    XFile? imageFile,
    Uint8List? editedImageBytes,
  }) async {
    final database = await DBHelper.instance.database;
    String photoPath = '';
    String? imageBase64;

    final sessionService = Get.find<PrefsService>();
    username = sessionService.getUsername() ?? '';

    if (auditId == 0) {
      Get.snackbar(
        "Error",
        "ID Audit tidak ditemukan!",
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    if (_isSubmitting) return;
    _isSubmitting = true;

    try {
      // SIMPAN EDITED IMAGE
      if (editedImageBytes != null && editedImageBytes.isNotEmpty) {
        final dir = await getApplicationDocumentsDirectory();
        final filePath = '${dir.path}/general_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File(filePath);
        await file.writeAsBytes(editedImageBytes);
        photoPath = filePath;
        imageBase64 = base64Encode(editedImageBytes);
        print("Trace: saved edited image at $photoPath");

      } else if (imageFile != null) {
        photoPath = imageFile.path;
        final bytes = await File(imageFile.path).readAsBytes();
        imageBase64 = base64Encode(bytes);
        print("Trace: using original image at $photoPath");
      }

      // INSERT KE SQLITE
      final insertedId = await database.insert(
        'general_issue',
        {
          'supplier_audit_id': auditId,
          'keterangan': keteranganController.text.trim(),
          'photo_path': photoPath,
          'is_synced': 0,
          'created_by': username,
          'created_at': DateTime.now().toIso8601String(),
          'id_lara' : auditItem.idOdoo ?? 0,
        },
      );

      print('✅ Inserted general_issue ID: $insertedId');
      print('keterangan      : ${keteranganController.text}');
      print('photo           : $photoPath');
      print('createdBy       : $username');
      print('id header lara  : ${auditItem.idOdoo}');


      // CLOSE DIALOG
      Get.back();

      // AUTO SYNC JIKA ONLINE
      if (Get.isRegistered<DashboardController>()) {
        final dash = Get.find<DashboardController>();
        if (dash.isOnline.value) {
          await triggerAutoSyncGeneral();
        }
      }

      // RESET FORM
      keteranganController.clear();
      imageFile = null;


    } catch (e) {
      print("❌ ERROR submitGeneralIssue: $e");
      
    } finally {
      _isSubmitting = false;
    }
  }

  // ===============================
  // EDIT ITEM
  // ===============================
  Future<void> submitEditGeneralIssue(
    BuildContext context, {
    XFile? imageFile,
    Uint8List? editedImageBytes, 
    required bool isDeletePhoto,
  }) async {
    String? imageBase64;

    print("🟡 submitEditGeneralIssue dipanggil");
    print("🟡 editingIssue: ${editingIssue?.id} - ${editingIssue?.keterangan}");
    print("🟡 keterangan baru: ${keteranganController.text}");

    if (editingIssue == null) {
      print("❌ editingIssue NULL, return");
      return;
    }

    final database = await DBHelper.instance.database;
    String photoPath = editingIssue!.photoPath;

    if (_isSubmitting) return;
    _isSubmitting = true;

    try {

      print("🟢 editedImageBytes: ${editedImageBytes?.length}");

      // HANDLE PHOTO

      if (isDeletePhoto) {
        photoPath = "";
        imageBase64 = null;
        print("🗑️ Photo dihapus");
        
      } else if (editedImageBytes != null && editedImageBytes.isNotEmpty) {
        final dir = await getApplicationDocumentsDirectory();
        final filePath = '${dir.path}/general_edit_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File(filePath);
        await file.writeAsBytes(editedImageBytes);
        photoPath = filePath;
        imageBase64 = base64Encode(editedImageBytes);
        print("Trace EDIT: saved edited image at $photoPath");

      } else if (imageFile != null) {
        photoPath = imageFile.path;
        final bytes = await File(imageFile.path).readAsBytes();
        imageBase64 = base64Encode(bytes);
        print("Trace EDIT: using original image at $photoPath");
      }

      // SESSION USER
      final sessionService = Get.find<PrefsService>();
      username = sessionService.getUsername() ?? '';

      // COPY MODEL
      final updated = editingIssue!.copyWith(
        keterangan: keteranganController.text.trim(),
        photoPath: photoPath,
        isSynced: 0,
        createdBy: username,
      );

      // UPDATE SQLITE
      print("🟡 updated.toMap(): ${updated.toMap()}");
      await database.update(
        'general_issue',
        updated.toMap(),
        where: 'id = ?',
        whereArgs: [editingIssue!.id],
      );
      print("✅ update SQLite selesai, id: ${editingIssue!.id}");

      // UPDATE UI LIST
      final index = generalList.indexWhere((e) => e.id == editingIssue!.id);
      if (index != -1) {
        generalList[index] = updated;
        generalList.refresh();
      }

      // CLOSE
      editingIssue = null;

      // AUTO SYNC
      if (Get.isRegistered<DashboardController>()) {
        final dash = Get.find<DashboardController>();
        if (dash.isOnline.value) {
          await triggerAutoSyncUpdateGeneral();
        }
      }

    } catch (e) {
      print("❌ ERROR submitEditGeneralIssue: $e");
    } finally {
      _isSubmitting = false;
      /// 🔥 RESET IMAGE EDIT (WAJIB)
      editedImageTemp = null;
    }
  }


  // ===============================
  // CONFIRM DELETE
  // ===============================
  // CONFIRM DELETE
  Future<void> confirmDelete(BuildContext context, int id) async {
    final result = await Get.dialog<bool>(
      const DeleteGeneralDialog(),
    );

    if (result == true) {
      final issue = generalList.firstWhere((e) => e.id == id);
      await deleteGeneralIssue(issue);
    }
  }

  // DELETE LOCAL
  Future<void> deleteGeneralIssue(GeneralIssueItem issue) async {
    try {
      final database = await DBHelper.instance.database;

      if ((issue.idLara ?? 0) != 0 && (issue.idGeneralLaraLine ?? 0) != 0) {

        // DELETE LARAVEL
        final laraDeleted = await deleteGeneralIssueLara(
          issue.idLara!,
          issue.idGeneralLaraLine!,
        );
        print("🔵 laraDeleted: $laraDeleted");

        // DELETE ODOO — skip kalau gagal/timeout
        try {
          await deleteGeneralIssueOdoo2(
            issue.idGeneralLaraLine!,
          ).timeout(
            const Duration(seconds: 5),
            onTimeout: () {
              print("⚠️ Odoo timeout, skip");
              return false;
            },
          );
        } catch (e) {
          print("⚠️ Odoo tidak bisa diakses, skip: $e");
        }
      }

      // 🔥 DELETE SQLITE — selalu dihapus
      if (issue.id != null) {
        await database.delete(
          'general_issue',
          where: 'id = ?',
          whereArgs: [issue.id],
        );

        generalList.removeWhere((e) => e.id == issue.id);
        update();
        print("✅ Deleted Local ID: ${issue.id}");
      }

      await loadGeneralIssues();

    } catch (e) {
      print("❌ ERROR deleteGeneralIssue: $e");
      Get.snackbar(
        "Error",
        "Terjadi kesalahan saat menghapus",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  // DELETE LARAVEL
  Future<bool> deleteGeneralIssueLara(int idLara, int idGeneralLaraLine) async {
    try {
      final url = Uri.parse("https://audit.ati.co.id/api/delete-general");

      final body = {
        "audit_supplier_id": idLara,
        "id": idGeneralLaraLine,
      };

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        print("✅ Delete Laravel success: ${response.body}");
        // await loadGeneralIssues();
        return true;
      } else {
        print("❌ Failed: ${response.body}");
        return false;
      }

    } catch (e) {
      print("❌ Odoo delete error: $e");
      return false;
    }
  }


  // DELETE ODOO
  Future<bool> deleteGeneralIssueOdoo2(int idGeneralLaraLine) async {
    try {
      final result = await odoo.call(
        "sis.nfp.audit.general.line",
        "delete_general_from_flutter",
        [idGeneralLaraLine],
      );
      await fetchScanHistory();

      return result == true;
      

    } catch (e) {
      print("❌ Odoo delete error: $e");
      return false;
    }
  }

  void resetForm() {
    keteranganController.clear();
    imageFile = null;
  }

  Future<void> triggerAutoSyncGeneral() async {
    await _autoSyncToOdooGeneral();
  }

  // AUTO SYNC KETIKA UPDATE / EDIT ISSUE
  Future<void> triggerAutoSyncUpdateGeneral() async {
    await _autoSyncToOdooUpdateGeneral();
  }


  Future<void> _autoSyncToOdooGeneral() async {
    try {
      await backgroundService.syncUnsyncedDataGeneral();
      print("✅ Auto-sync selesai.");
      await fetchScanHistory();
      
      // scanHistory.refresh();
    } catch (e, s) {
      print("❌ Gagal auto-sync: $e");
      print(s);
    }
  }


  Future<void> _autoSyncToOdooUpdateGeneral() async {
    try {
      await backgroundService.syncUnsyncedDataUpdateGeneral();
      print("✅ Auto-sync selesai.");
      await fetchScanHistory();
      
      // scanHistory.refresh();
    } catch (e, s) {
      print("❌ Gagal auto-sync: $e");
      print(s);
    }
  }

  Future<void> fetchScanHistory() async {
    try {
      if (auditId != null) {
        final data = await DBHelper.instance.getGeneralIssuesAudit(auditId!);

        print("🟡 raw data fetchScanHistory: $data");

        generalList.assignAll(
          data.map((e) => GeneralIssueItem.fromMap(e)).toList(),
        );

        generalList.refresh();

        print("📋 Fetch history: ${data.length} record");
      }
      
    } catch (e) {
      print("❌ Error fetch history: $e");
    } finally {
      print("APA INI?");
    }
  }

  // ===============================
  // UPLOAD MANUAL TO ODOO BY BUTTON
  // ===============================
  Future<void> uploadOdoo() async {
    try {
      final isConnected = await hasInternet();

      if (!isConnected) {

        SnackbarHelper.showError("Tidak ada koneksi: Periksa internet Anda terlebih dahulu");
        return;
      }

      print("🚀 Upload Quest mulai");

      await backgroundService.syncUnsyncedDataGeneral();

      await fetchScanHistory();

      print("✅ Upload Quest selesai");

    } catch (e, s) {
      print("❌ Upload Quest error: $e");
      print(s);

      SnackbarHelper.showError("Upload Quest gagal: $e");

      rethrow;
    }
  }

  Future<bool> hasInternet() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }
}