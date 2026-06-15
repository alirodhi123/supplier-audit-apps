import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:supplier_audit_apps/controllers/dashboard_controller.dart';
import 'package:supplier_audit_apps/controllers/login_controller.dart';
import 'package:supplier_audit_apps/models/dashboard_audit_model.dart';
import 'package:supplier_audit_apps/models/improvement_model.dart';
import 'package:supplier_audit_apps/odoo.dart';
import 'package:supplier_audit_apps/services/background_service.dart';
import 'package:supplier_audit_apps/services/db_helper.dart';
import 'package:intl/intl.dart';
import 'package:supplier_audit_apps/services/session_service.dart';
import 'package:supplier_audit_apps/widgets/widgets_issues/custom_delete_issue_dialog.dart';
import 'package:supplier_audit_apps/widgets/custom_loading_dialog.dart';
import 'package:supplier_audit_apps/widgets/custom_snackbar.dart';
import 'package:supplier_audit_apps/widgets/custom_sync_dialog.dart';
import 'package:supplier_audit_apps/widgets/widgets_issues/custom_view_improvement_issues.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supplier_audit_apps/services/db_helper.dart';

class ImprovementIssuesController extends GetxController {

  late OdooService odoo;
  final issuesList = <ImprovementModel>[].obs;
  late String username;
  // var issuesList = <Map<String, dynamic>>[].obs;
  late AuditItem auditItem;
  final DBHelper db = DBHelper.instance;
  int? auditId;
  int? odooauditId;
  int? idIssuesLine;
  int? idIssuesLaraLine;
  String createdBy = "";
  // String selectedCategory = "Mayor";
  var selectedCategory = "Minor".obs;
  XFile? image;
  bool _isSubmitting = false;
  ImprovementModel? editingIssue;

  late final BackgroundService backgroundService;
  final issues = TextEditingController();
  
  get sessionService => null;
  Uint8List? editedImageTemp;
  // final category = TextEditingController();

  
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
      odooauditId = auditItem.idOdoo;
      // createdBy = loginController.usernameController.text;

      
    } else {
      print("⚠️ No AuditItem passed!");
    }

    loadIssues();


  }

  // ========================
  // LOAD ISSUES
  // ========================
  Future<void> loadIssues() async {
    final db = await DBHelper.instance.database;

    final issuesData = await db.query(
      "improvement_issue",
      where: "supplier_audit_id = ?",
      whereArgs: [auditItem.id],
    );

    // 🔹 Map dari Map<String,dynamic> ke ImprovementModel
    final mappedIssues = issuesData.map((e) => ImprovementModel(
          id: e['id'] as int?,
          supplierAuditId: e['supplier_audit_id'] as int,
          category: e['category'] as String? ?? '',
          issues: e['issues'] as String? ?? '',
          photoPath: e['photo_path'] as String? ?? '',
          idOdoo: e['id_odoo'] as int?,
          idLara: e['id_lara'] as int?,
          idIssuesLine: e['id_issues_line'] as int?,
          idIssuesLaraLine: e['id_issues_lara_line'] as int?,
          isSynced: e['is_synced'] as int? ?? 0,
          createdBy: e['created_by'] as String? ?? '',
        )).toList();

    issuesList.assignAll(mappedIssues);
    print("✅ Loaded ${mappedIssues.length} issues for supplierAuditId: ${auditItem.id}");
  }



  // ================================
  // VIEW ISSUE
  // ================================
  // Future<void> viewIssue(int id) async {
  //   print("⚠️ View Issue with id $id ");
  //   try {
  //     // Cari issue berdasarkan id di list lokal
  //     final issue = issuesList.firstWhere(
  //       (element) => element.id == id,
  //     );

  //     if (issue == null) {
  //       print("⚠️ Issue with id $id not found");
  //       return;
  //     }

  //     // Panggil dialog
  //     await _showIssueDialog(issue);

  //   } catch (e) {
  //     print("🔴 Error viewIssue: $e");
  //   }
  // }

  // Future<void> _showIssueDialog(ImprovementModel issue) async {
  //   await Get.dialog(
  //     AlertDialog(
  //       title: const Text("Issue Detail"),
  //       content: SingleChildScrollView(
  //         child: Column(
  //           crossAxisAlignment: CrossAxisAlignment.start,
  //           mainAxisSize: MainAxisSize.min,
  //           children: [
  //             const Text("Issues:", style: TextStyle(fontWeight: FontWeight.bold)),
  //             Text(issue.issues ?? "-"),
  //             const SizedBox(height: 12),
  //             const Text("Category:", style: TextStyle(fontWeight: FontWeight.bold)),
  //             Text(issue.category ?? "-"),
  //             const SizedBox(height: 12),
  //             const Text("Photo:", style: TextStyle(fontWeight: FontWeight.bold)),
  //             const SizedBox(height: 8),
  //             if (issue.photoPath != null && issue.photoPath!.isNotEmpty)
  //               Image.file(
  //                 File(issue.photoPath!),
  //                 width: 150,
  //                 height: 150,
  //                 fit: BoxFit.cover,
  //               )
  //             else
  //               Container(
  //                 width: 150,
  //                 height: 150,
  //                 color: Colors.grey[200],
  //                 child: const Icon(Icons.image_not_supported, size: 40),
  //               ),
  //           ],
  //         ),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Get.back(),
  //           child: const Text("Close"),
  //         ),
  //       ],
  //     ),
  //   );
  // }



  // void showTempSnackbar() {
  //   Get.snackbar(
  //     "Info",
  //     "View sementara (belum masuk halaman detail)",
  //     snackPosition: SnackPosition.BOTTOM,
  //     margin: const EdgeInsets.all(12),
  //     borderRadius: 12,
  //     backgroundColor: const Color(0xFF37BC7D),
  //     colorText: Colors.white,
  //     duration: const Duration(seconds: 2),
  //   );
  // }


  // =======================
  // VIEW ISSUES
  // =======================
  Future<void> viewIssue(ImprovementModel issue) async {
    await Get.dialog(
      ViewIssueDialog(issue: issue),
      barrierDismissible: false,
    );
  }

  // ================================
  // EDIT ISSUE
  // ================================  
  Future<void> submitEditImprovement(
    BuildContext context, {
    XFile? imageFile,
    Uint8List? editedImageBytes,
    required bool isDeletePhoto,
  }) async {
    String? imageBase64;

    if (editingIssue == null) return;

    final database = await db.database;
    String photoPath = editingIssue!.photoPath;

    if (_isSubmitting) return;
    _isSubmitting = true;

    try {

      /// 🔹 HANDLE PHOTO (SAMA PERSIS DENGAN SUBMIT ADD)
      if (isDeletePhoto) {
        photoPath = "";
        imageBase64 = null;
        print("🗑️ Photo dihapus");
        
      } else if (editedImageBytes != null && editedImageBytes.isNotEmpty) {
        final dir = await getApplicationDocumentsDirectory();
        final filePath =
            '${dir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.png';

        final file = File(filePath);
        await file.writeAsBytes(editedImageBytes);

        photoPath = filePath;
        print("Trace EDIT: saved edited image at $photoPath");

        /// ✅ BASE64 dari edited image langsung
        imageBase64 = base64Encode(editedImageBytes);

      } else if (imageFile != null) {
        photoPath = imageFile.path;
        print("Trace EDIT: using original image at $photoPath");
        /// ✅ BASE64 dari file path
        final bytes = await File(imageFile.path).readAsBytes();
        imageBase64 = base64Encode(bytes);
      }

      /// 🔹 SESSION USER (SAMA)
      final sessionService = Get.find<PrefsService>();
      username = sessionService.getUsername() ?? '';

      /// 🔹 COPY MODEL (SAMA FLOW)
      final updated = editingIssue!.copyWith(
        issues: issues.text,
        category: selectedCategory.value,
        photoPath: photoPath,
        isSynced: 0,
        createdBy: username,
        idIssuesLine: idIssuesLine,
        idIssuesLaraLine: idIssuesLaraLine,
      );

      /// 🔹 UPDATE SQLITE
      await database.update(
        "improvement_issue",
        updated.toMap(),
        where: "id = ?",
        whereArgs: [editingIssue!.id],
      );

      /// 🔹 UPDATE UI LIST
      final index = issuesList.indexWhere((e) => e.id == editingIssue!.id);

      if (index != -1) {
        issuesList[index] = updated;
        issuesList.refresh();
      }

      /// 🔹 CLOSE
      editingIssue = null;

      Get.back(result: updated);

      /// 🔹 AUTO SYNC (SAMA)
      if (Get.isRegistered<DashboardController>()) {
        final dash = Get.find<DashboardController>();
        if (dash.isOnline.value) {
          await triggerAutoSyncUpdate();
        }
      }

    } catch (e) {
      print("❌ ERROR submitEditImprovement: $e");
    } finally {
      _isSubmitting = false;
      editedImageTemp = null;
    }
  }

  
  // =======================
  // SUBMIT ISSUES
  // =======================
  Future<void> submitImprovement(
    BuildContext context, {
    XFile? imageFile,           // <- original image
    Uint8List? editedImageBytes, // <- hasil edit
  }) async {
    final database = await db.database;
    String photoPath = '';
    String? imageBase64;

    int insertedCount = 0;

    final sessionService = Get.find<PrefsService>();
    username = sessionService.getUsername() ?? '';

    if (auditId == null) {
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
      // 🔹 Simpan hasil edit image dulu

      // 🔹 Simpan edited image jika ada
      if (editedImageBytes != null && editedImageBytes.isNotEmpty) {
        final dir = await getApplicationDocumentsDirectory();
        final filePath = '${dir.path}/edited_${DateTime.now().millisecondsSinceEpoch}.png';
        final file = File(filePath);
        await file.writeAsBytes(editedImageBytes);
        photoPath = filePath;
        print("Trace: saved edited image at $photoPath");

        /// ✅ BASE64 dari edited image langsung
        imageBase64 = base64Encode(editedImageBytes);

        
      } else if (imageFile != null) {
        photoPath = imageFile.path;
        print("Trace: using original image at $photoPath");
        /// ✅ BASE64 dari file path
        final bytes = await File(imageFile.path).readAsBytes();
        imageBase64 = base64Encode(bytes);
      }

      // 🔹 Buat model dulu
      final data = ImprovementModel(
        supplierAuditId: auditId!,
        category: selectedCategory.value,
        issues: issues.text,
        photoPath: photoPath ?? "",
        idOdoo: odooauditId,
        idLara: odooauditId,
        createdAt: DateTime.now().toIso8601String(),
        isSynced: 0,
        createdBy: username,
        idIssuesLine: idIssuesLine,
        idIssuesLaraLine: idIssuesLaraLine,
      );

      // 🔹 Insert ke SQLite
      final insertedImprovementId = await database.insert(
        'improvement_issue',
        data.toMap(),
      );


      print('✅ Inserted improvement_issue ID: $insertedImprovementId');
      print('issues         : ${issues.text}');
      print('Category       : ${selectedCategory.value}');
      print('Photo          : $imageBase64');
      print('CreatedBy      : $username');

      // 🔹 Tambahkan ke list UI
      issuesList.add(
        data.copyWith(id: insertedImprovementId),
      );

      // 🔹 Close dialog
      Get.back(
        result: data.copyWith(id: insertedImprovementId),
      );

      // panggil dashboard controller
      if (Get.isRegistered<DashboardController>()) {
        final dash = Get.find<DashboardController>();
        if (dash.isOnline.value) {
          await triggerAutoSync();
        }
      }

      // 🔹 Reset form
      selectedCategory.value = "Minor";
      issues.clear();
      image = null;// jangan lupa reset editedImage juga
      // await fetchScanHistory();

    } catch (e) {
      print("❌ ERROR submitImprovement: $e");
    } finally {
      _isSubmitting = false;
    }
  }


  // =================
  // DELETE ISSUES
  // =================
  Future<void> confirmDeleteIssue(
    BuildContext context,
    int id,
  ) async {

    final result = await Get.dialog<bool>(
      const DeleteIssueDialog(),
    );

    if (result == true) {
      final issue = issuesList.firstWhere((e) => e.id == id);
      await deleteImprovement(issue);
    }
  }


  // Future<void> deleteImprovement(int id) async {
  //   try {
  //     final database = await db.database;

  //     // 🔥 Delete dari SQLite
  //     await database.delete(
  //       'improvement_issue',
  //       where: 'id = ?',
  //       whereArgs: [id],
  //     );

  //     // 🔥 Remove dari List UI
  //     issuesList.removeWhere((e) => e.id == id);

  //     print("✅ Deleted improvement ID: $id");

  //   } catch (e) {
  //     print("❌ ERROR deleteImprovement: $e");
  //   }
  // }

  Future<void> deleteImprovement(ImprovementModel issue) async {
    try {
      final database = await db.database;

      if (
        (issue.idOdoo ?? 0) != 0 &&
        (issue.idIssuesLaraLine ?? 0) != 0
      ) {

        print("🔵 START DELETE LARA...");

        // DELETE LARAVEL
        final laraDeleted = await deleteImprovementLara(
          issue.supplierAuditId,
          issue.idIssuesLaraLine!,
        );
        print("🔵 laraDeleted: $laraDeleted");

        // DELETE ODOO — skip kalau gagal/timeout
        try {
          await deleteImprovementOdoo(
            issue.idIssuesLaraLine!,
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
          'improvement_issue',
          where: 'id = ?',
          whereArgs: [issue.id],
        );

        issuesList.removeWhere((e) => e.id == issue.id);
        update();
        print("✅ Deleted Local ID: ${issue.id}");
      }

      await fetchScanHistory();

    } catch (e) {
      print("❌ ERROR deleteImprovement: $e");
      Get.snackbar(
        "Error",
        "Terjadi kesalahan saat menghapus",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }


  // DELETE LARA
  Future<bool> deleteImprovementLara(int idOdoo, int idIssuesLaraLine) async {
    try {
      final url = Uri.parse("https://audit.ati.co.id/api/delete-issue");

      // 🔥 JSON body
      final body = {
        "audit_supplier_id": idOdoo,
        "id": idIssuesLaraLine,
      };

      print("🔵 DELETE LARA PAYLOAD: $body");

      final response = await http.post(
        url,
        headers: {
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
        body: jsonEncode(body),
      );

      if (response.statusCode == 200) {
        print("✅ Delete success: ${response.body}");
        // await fetchScanHistory();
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
  Future<bool> deleteImprovementOdoo(int idIssuesLaraLine) async {
    try {
      final result = await odoo.call(
        "sis.nfp.audit.issue.line",
        "delete_issue_from_flutter",
        [idIssuesLaraLine],
      );
      // await fetchScanHistory();

      return result == true;
      

    } catch (e) {
      print("❌ Odoo delete error: $e");
      return false;
    }
  }


  // RESET FORM KETIKA ADD BARU
  void resetForm() {
    issues.clear();
    selectedCategory.value = "Minor";
    image = null;
    editingIssue = null;
  }


  // AUTO SYNC KETIKA  ADD DATA BARU
  // fungsi auto sync odoo
  Future<void> triggerAutoSync() async {
    await _autoSyncToOdoo();
  }

  Future<void> _autoSyncToOdoo() async {
    try {
      await backgroundService.syncUnsyncedData();
      print("✅ Auto-sync selesai.");
      await fetchScanHistory();
      
      // scanHistory.refresh();
    } catch (e, s) {
      print("❌ Gagal auto-sync: $e");
      print(s);
    }
  }

  // AUTO SYNC KETIKA UPDATE / EDIT ISSUE
  Future<void> triggerAutoSyncUpdate() async {
    await _autoSyncToOdooUpdate();
  }

  Future<void> _autoSyncToOdooUpdate() async {
    try {
      await backgroundService.syncUnsyncedDataUpdate();
      print("✅ Auto-sync selesai.");
      await fetchScanHistory();
      
      // scanHistory.refresh();
    } catch (e, s) {
      print("❌ Gagal auto-sync: $e");
      print(s);
    }
  }


  /// 🔹 Ambil data history lokal
  Future<void> fetchScanHistory() async {
    try {
      if (auditId != null) {
        final data = await DBHelper.instance.getIssuesAudit(auditId!);

        issuesList.assignAll(
          data.map((e) => ImprovementModel.fromMap(e)).toList(),
        );

        issuesList.refresh();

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

      print("🚀 Upload Lara mulai");

      await backgroundService.syncUnsyncedData();
      // await backgroundService.syncUnsyncedDataUpdateQuest();
      // await backgroundService.syncUnsyncedDataGeneral();

      await fetchScanHistory();

      print("✅ Upload Lara selesai");


    } catch (e, s) {
      print("❌ Upload Lara error: $e");
      print(s);
      rethrow;
    } 
  }



}

