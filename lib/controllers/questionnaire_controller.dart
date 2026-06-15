import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:supplier_audit_apps/controllers/dashboard_controller.dart';
import 'package:supplier_audit_apps/models/dashboard_audit_model.dart';
import 'package:supplier_audit_apps/models/questionnaire_model.dart';
import 'package:supplier_audit_apps/odoo.dart';
import 'package:supplier_audit_apps/services/background_service.dart';
import 'package:supplier_audit_apps/services/db_helper.dart';
import 'package:supplier_audit_apps/services/session_service.dart';
import 'package:supplier_audit_apps/widgets/custom_loading_dialog.dart';
import 'package:supplier_audit_apps/widgets/custom_snackbar.dart';
import 'package:supplier_audit_apps/widgets/widgets_quest/custom_view_image_quest.dart';

class QuestionnaireController extends GetxController {

  var questions = <Map<String, dynamic>>[].obs;
  final questList = <Questionnaire>[].obs;

  late AuditItem auditItem;
  final DBHelper db = DBHelper.instance;
  int? auditId;
  int? odooauditId;
  int? idQuestLine;
  bool _isSubmitting = false;
  bool isSynced = false;
  String? ketEvidence;
  Questionnaire? editingQuest;
  XFile? image;
  var isLoading = true.obs;
  Uint8List? editedImageTemp;

  List<XFile> images = [];
  List<Uint8List> editedImagesTemp = [];

  late final BackgroundService backgroundService;
  late OdooService odoo;

  @override
  void onInit() {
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


    loadQuestions();
  }

  Future<void> loadQuestions() async {
    final db = await DBHelper.instance.database;

    final questionData = await db.query(
      "quest_line",
      where: "supplier_audit_id = ?",
      whereArgs: [auditItem.id],
    );

    // final mappedIssues = questionData.map((e) => Questionnaire(
    //     id: e['id'] as int,
    //     supplierAuditId: e['supplier_audit_id'] as int,
    //     categoryName: e['category_klausul_name'] as String? ?? '',
    //     questionIndo: e['sub_klausul_indo'] as String? ?? '',
    //     questionEng: e['sub_klausul_eng'] as String? ?? '',
    //     idOdoo: e['id_odoo'] as int?,
    //     idQuestLine: e['id_quest_line'] as int?,
    //     noKlausul: e['no_klausul'] as int? ?? 0,
    //     answer: e['answer'] as String? ?? '',
    //     photoPath: e['photo_path'] as String? ?? '',
    //     isCategory: (e['is_category'] ?? 0) == 1,
    //   )).toList();

    // questList.assignAll(mappedIssues);

    questions.assignAll(questionData);

    print("===== QUESTION LIST =====");
    
    print("TOTAL DATA : ${questionData.length}");

  }

  Future<void> setActiveQuest(int auditId) async {
    final database = await db.database;

    // Reset semua audit
    await database.update(
      'quest_line',
      {'is_active': 0},
    );

    // Set audit dipilih jadi aktif
    await database.update(
      'quest_line',
      {'is_active': 1},
      where: 'id = ?',
      whereArgs: [auditId],
    );

    print("✅ Audit aktif diset: $auditId");
  }

  


  // ===========================-
  // VIEW QUESTIONNAIRE
  // ============================
  // Fungsi untuk menampilkan foto
  Future<void> viewQuestImage(Questionnaire quest) async {
    print("VIEW QUEST (OLD) $quest");

    final database = await db.database;

    final freshData = await database.query(
      "quest_line",
      where: "id = ?",
      whereArgs: [quest.id],
    );

    if (freshData.isEmpty) {
      print("❌ Data tidak ditemukan di SQLite");
      return;
    }

    // 🔥 TAMBAHKAN INI untuk debug
    print("🔥 RAW MAP FROM DB: ${freshData.first}");
    print("🔥 KET_EVIDENCE VALUE: ${freshData.first['ket_evidence']}");
    print("🔥 KET_EVIDENCE TYPE: ${freshData.first['ket_evidence'].runtimeType}");

    final updatedQuest = Questionnaire.fromMap(freshData.first);
    print("🔥 AFTER fromMap ket: ${updatedQuest.ketEvidence}");
  

    await Get.dialog(
      ViewImageDialog(quest: updatedQuest),
      barrierDismissible: false,
    );
  }

  // ============================
  // UPLOAD QUESTIONNAIRE
  // ============================
  /// Fungsi untuk upload/edit image dan update quest_line
  Future<void> uploadQuestImage({
    required XFile? imageFile,
    Uint8List? editedImageBytes, 
    required bool isDeletePhoto,
    String? ketEvidence,
  }) async {
    String? imageBase64;
    // List<String> multiPhotoPaths = List<String>.from(editingQuest!.photoPaths ?? []);
    List<String> multiPhotoPaths = [];

    if (editingQuest == null) return;
    if (_isSubmitting) return;

    _isSubmitting = true;
    isSynced = true;

    print("submit image: $_isSubmitting");

    try {
      Uint8List? finalBytes;

      // 🔥 DELETE ALL
      if (isDeletePhoto) {
        multiPhotoPaths.clear();
        imageBase64 = null;
      } 
      
      // 🔥 MULTI IMAGE PROCESS (INI YANG UTAMA)
      else if (images.isNotEmpty) {
        final dir = await getApplicationDocumentsDirectory();

        for (int i = 0; i < images.length; i++) {
          final timestamp = DateTime.now().millisecondsSinceEpoch;
          String filePath = '${dir.path}/quest_multi_${timestamp}_$i.png';

          Uint8List bytes;

          if (i < editedImagesTemp.length && editedImagesTemp[i].isNotEmpty) {
            bytes = editedImagesTemp[i];
          } else {
            bytes = await File(images[i].path).readAsBytes();
          }

          final file = File(filePath);
          await file.writeAsBytes(bytes);

          multiPhotoPaths.add(filePath);

          if (i == 0) {
            imageBase64 = base64Encode(bytes);
          }
        }
      } 
      
      // 🔥 FALLBACK SINGLE (kalau masih kepakai)
      else if (editedImageBytes != null && editedImageBytes.isNotEmpty) {
        final dir = await getApplicationDocumentsDirectory();
        final filePath =
            '${dir.path}/quest_${DateTime.now().millisecondsSinceEpoch}.png';

        final file = File(filePath);
        await file.writeAsBytes(editedImageBytes);

        multiPhotoPaths.add(filePath);
        imageBase64 = base64Encode(editedImageBytes);
      } 
      
      else if (imageFile != null) {
        final bytes = await File(imageFile.path).readAsBytes();

        final dir = await getApplicationDocumentsDirectory();
        final filePath =
            '${dir.path}/quest_${DateTime.now().millisecondsSinceEpoch}.png';

        final file = File(filePath);
        await file.writeAsBytes(bytes);

        multiPhotoPaths.add(filePath);
        imageBase64 = base64Encode(bytes);
      }


      print("🔥 PARAM KET: $ketEvidence");  
      // 🔥 UPDATE OBJECT
      final updated = editingQuest!.copyWith(
        photoPath: "", // 🔥 WAJIB kosongkan
        photoPaths: multiPhotoPaths,
        isSynced: false,
        isImageEvidence: multiPhotoPaths.isNotEmpty ? 1 : 0,
        ketEvidence: (ketEvidence ?? "").trim(),
      );

      print("🔥 UPDATED MAP: ${updated.toMap()}");
      print("🔥 UPDATE ID: ${updated.id}");

      // 🔹 UPDATE SQLITE
      final database = await db.database;
      await database.update(
        "quest_line",
        updated.toMap(),
        where: "id = ?",
        whereArgs: [updated.id],
      );

      // 🔥 CEK LANGSUNG DB SETELAH UPDATE
      final check = await database.query(
        "quest_line",
        where: "id = ?",
        whereArgs: [updated.id],
      );

      print("🔥 DB AFTER UPDATE: $check");

      print("🔹 Updating quest_line with data:");
      print(updated.toMap());

      // 🔹 UPDATE UI LIST
      final updatedMap = updated.toMap();

      final index = questions.indexWhere((e) => e['id'] == updatedMap['id']);

      if (index != -1) {
        questions[index] = updatedMap;
        questions[index]['is_synced'] = 0;
        questions.refresh();
      }

      editingQuest = null;

      Get.back();

      bool triggered = false;

      if (Get.isRegistered<DashboardController>()) {
        final dash = Get.find<DashboardController>();

        print("🔥 DASHBOARD FOUND, ONLINE: ${dash.isOnline.value}");

        if (dash.isOnline.value) {
          await triggerAutoSyncUpdate();
          triggered = true;
        }
      }

      // if (!triggered) {
      //   print("🔥 FALLBACK SYNC LANGSUNG");

      //   await backgroundService.syncUnsyncedDataUpdateQuest();
      // }

      print("✅ Image updated successfully: $multiPhotoPaths");
      questList.clear();
      questions.refresh();
    } catch (e) {
      print("❌ ERROR uploadQuestImage: $e");
    } finally {
      _isSubmitting = false;
      editedImageTemp = null;
      images.clear();
      editedImagesTemp.clear();
    }
  }

  Future<void> triggerAutoSyncUpdate() async {
    print("🔥 MASUK triggerAutoSyncUpdate");
    await _autoSyncToOdooUpdate();
  }

  Future<void> _autoSyncToOdooUpdate() async {
    try {
      await backgroundService.syncUnsyncedDataUpdateQuest();
      print("✅ Auto-sync selesai.");
      await fetchScanHistoryQuest();
      questions.refresh();
      
      // scanHistory.refresh();
    } catch (e, s) {
      print("❌ Gagal auto-sync: $e");
      print(s);
    }
  }

  Future<void> fetchScanHistoryQuest() async {
    try {
      isLoading.value = true;
      
      if (auditId != null) {
        final data = await DBHelper.instance.getQuestAudit(auditId!);

        questions.assignAll(
          data
        );
        questions.refresh();

        print("📋 Fetch history: ${data.length} record");
      }
      
    } catch (e) {
      print("❌ Error fetch history: $e");
    } finally {
      isLoading.value = false;
      ModernLoading.close();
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

      await backgroundService.syncUnsyncedDataUpdateQuest();

      await fetchScanHistoryQuest();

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
