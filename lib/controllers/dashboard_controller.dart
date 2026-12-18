import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import 'package:supplier_audit_apps/controllers/session_controller.dart';
import 'package:supplier_audit_apps/models/dashboard_audit_model.dart';
import 'package:supplier_audit_apps/models/login_model.dart';
import 'package:supplier_audit_apps/odoo.dart';
import 'package:supplier_audit_apps/services/background_service.dart';
import 'package:supplier_audit_apps/services/db_helper.dart';
import 'package:supplier_audit_apps/services/session_service.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:supplier_audit_apps/widgets/custom_loading_dialog.dart';
import 'package:supplier_audit_apps/widgets/custom_snackbar.dart';
import 'package:supplier_audit_apps/widgets/custom_sync_dialog.dart';

enum AuditStatus {
  all,
  auditDay,
  auditResult,
  finish,
}

class DashboardController extends GetxController {
  late Rx<LoginModel> model = LoginModel(
    host    : sessionService.getHost(), 
    db      : sessionService.getDb(),
    username: sessionService.getUsername(),
    password: sessionService.getPass(),
  ).obs;

  /// 🔥 INI YANG DIPANTAU OLEH Obx
  // var fetchAudit = <Map<String, dynamic>>[].obs;
  var fetchAudit = <AuditItem>[].obs;
  var allAuditData = <AuditItem>[].obs;
  var isLoading = true.obs;
  final DBHelper db = DBHelper.instance;
  
  PrefsService sessionService = Get.find();
  var tabIndex = 0.obs;
  final searchController = TextEditingController();
  final RxString searchText = "".obs;
  final RxBool isSyncing = false.obs;
  final isOnline = true.obs;
  final selectedStatus = AuditStatus.all.obs;
  final pageController = PageController();

  /// 🔹 Listener untuk koneksi internet
  StreamSubscription? _connectionSub;
  late final BackgroundService backgroundService;
  final FocusNode searchFocusNode = FocusNode();


  @override
  Future<void> onInit() async {
    super.onInit();

    
    final sessionController = Get.find<SessionController>();
    final session = sessionController.session.value;(); // panggil load session dari shared prefs


    // Cek koneksi awal
    await _checkInitialConnection();

    // Kalau online, langsung sync
    if (isOnline.value) {
      print("🌐 Online saat init — jalankan auto-sync...");
      // await _autoSyncToOdoo();
    }

    // inisialisasi background service
    try {
      final odoo = Get.find<OdooService>();
      backgroundService = BackgroundService(odoo);
      print("🔧 BackgroundService initialized");
    } catch (e) {
      print("❌ OdooService belum tersedia di GetX: $e");
    }

    // Listener realtime perubahan koneksi
    _connectionSub = Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) async {
      print("📡 Connectivity event: $results");
      final result =
          results.isNotEmpty ? results.first : ConnectivityResult.none;
      bool hasInternet = false;
      if (result != ConnectivityResult.none) {
        hasInternet = await InternetConnectionChecker().hasConnection;
      }
      isOnline.value = hasInternet;
      if (hasInternet) {
        print("📶 Tersambung internet — auto-sync jalan...");
        // await _autoSyncToOdoo();
      } else {
        print("🚫 Offline — tunda sync...");
      }
    });


    // Ambil data pertama kali
    await fetchDashboardAudit();

  }

  


  Future<void> setActiveAudit(int auditId) async {
    final database = await db.database;

    // Reset semua audit
    await database.update(
      'supplier_audit',
      {'is_active': 0},
    );

    // Set audit dipilih jadi aktif
    await database.update(
      'supplier_audit',
      {'is_active': 1},
      where: 'id = ?',
      whereArgs: [auditId],
    );

    print("✅ Audit aktif diset: $auditId");
  }



  // ====== CEK ONLINE OFLINE =======
  void setOnline(bool value) {
    isOnline.value = value;
  }

  Future<void> _checkInitialConnection() async {
    isOnline.value = await InternetConnectionChecker().hasConnection;
  }

  // SET STATUS FILTER
  void setStatus(AuditStatus status) {
    selectedStatus.value = status;
    if (status == AuditStatus.all) {
      fetchAudit.assignAll(allAuditData);
    } else {
      final statusStr = _statusToString(status);
      fetchAudit.assignAll(
        allAuditData.where((item) => item.status == statusStr).toList()
      );
    }
  }

String _statusToString(AuditStatus status) {
    switch (status) {
      case AuditStatus.all:         return '';
      case AuditStatus.auditDay:    return 'audit_day';
      case AuditStatus.auditResult: return 'audit_result';
      case AuditStatus.finish:      return 'finish';
    }
  }

  // =======================
  // KETIKA KLIK ICON SYNC 
  // ==================
  Future<void> syncData() async {
    // animasi kucing
    // SyncDialog.showSyncDialog();

    // animasi jam pasir
    ModernLoading.show(message: "Sync Data...");

    try {
      // 🔥 LOGIC ASLI (SAMA DENGAN LOGIN)
      // await DBHelper.instance.deleteOldData();
      await backgroundService.syncDataOdooAllInput();

      
      // 🔥 WAJIB: refresh data setelah sync
      await fetchDashboardAudit();

      // jalankan pop up sync success
      WidgetsBinding.instance.addPostFrameCallback((_) {
        SyncSuccessDialog.show();
      });
      print("🚀 sync suksesssss.");

    } catch (e) {
      // SyncDialog.closeSyncDialog();
      ModernLoading.close();
      SnackbarHelper.showError("SYNC GAGAL : ${e.toString()}");
      print("❌ Gagal sync: $e");
      
    } finally {
      isSyncing.value = false;
      // SyncDialog.closeSyncDialog();
      print("✅ sync selesai.");
      

      ModernLoading.close();
    }
  }


  // UNTUK SWIPE LEFT RIGHT DASHBOARD & ON TAP
  void changeTab(int index) {
    tabIndex.value = index;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void onPageChanged(int index) {
    tabIndex.value = index;
  }


  void onSearchChanged(String value) {
    searchText .value = value;
  }

  void onSearchSubmit() async {
    searchFocusNode.unfocus();

    final keyword = searchText.value.trim();

    isLoading.value = true;

    if (keyword.isEmpty) {
      /// 🔥 KOSONG → AMBIL SEMUA DATA
      final allData = await DBHelper.instance.getDashboardAudit();
      // 🔥 mapping dari Map ke AuditItem
      final allItems = allData.map((e) => AuditItem.fromMap(e)).toList();

      // assign ke RxList<AuditItem>
      fetchAudit.assignAll(allItems);
    } else {
      /// 🔥 ADA ISI → FILTER
      final result = await DBHelper.instance.searchSupplierAudit(keyword);
      fetchAudit.assignAll(result);
    }

    isLoading.value = false;
  }

  // KETIKA KLIK ICON x DI SEARCH BAR
  void onClearSearch() {
    // reset list data
    searchController.clear();     // 🔥 hapus teks di TextField
    searchText.value = "";        // 🔥 update Obx
    FocusManager.instance.primaryFocus?.unfocus(); // 🔥 tutup keybo
  }

  @override
  void onClose() {
    searchFocusNode.unfocus();   // 🔥 PENTING
    searchController.dispose();
    super.onClose();
  }

  /// 🔹 Ambil data history lokal
  /// AMBIL DARI SQLITE
  Future<void> fetchDashboardAudit() async {
    try {
      isLoading.value = true;
      final data = await DBHelper.instance.getDashboardAudit(); // biasanya List<Map>
      
      // Mapping Map → AuditItem
      fetchAudit.assignAll(data.map((e) => AuditItem.fromMap(e)).toList());
      allAuditData.assignAll(fetchAudit);
      
      
      print("📋 Fetch data audit: ${fetchAudit.length} record");
    } catch (e) {
      print("❌ Error fetch data audit: $e");
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> testOdooConnection() async {
    try {
      Get.dialog(
        const Center(child: CircularProgressIndicator()),
        barrierDismissible: false,
      );

      final s = model.value;

      final url = Uri.parse("${s.host}/jsonrpc");

      final body = jsonEncode({
        "jsonrpc": "2.0",
        "method": "call",
        "params": {
          "service": "common",
          "method": "version",
          "args": [],
        },
        "id": 1,
      });

      final response = await http
          .post(
            url,
            headers: {"Content-Type": "application/json"},
            body: body,
          )
          .timeout(const Duration(seconds: 10));

      Get.back();

      if (response.statusCode == 200) {
        SnackbarHelper.showSuccess("Server Online, odoo server reachable");

      } else {
        Get.snackbar(
          "Server Error",
          "Status code: ${response.statusCode}",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.back();

      Get.snackbar(
        "Connection Failed ❌",
        "Server unreachable",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      SnackbarHelper.showError("Connection Failed, server unreachable");
    }
  }


  Future<void> testPortalConnection({String? endpoint}) async {
    Get.dialog(
      const Center(child: CircularProgressIndicator()),
      barrierDismissible: false,
    );

    try {
      const baseUrl = "https://audit.ati.co.id";

      final url = Uri.parse(
        endpoint != null
            ? "$baseUrl${endpoint.startsWith('/') ? endpoint : '/$endpoint'}"
            : baseUrl,
      );

      debugPrint("🔗 Testing URL: $url");

      final response = await http
          .head(
            url,
            headers: {"Accept": "application/json"},
          )
          .timeout(const Duration(seconds: 10));

      debugPrint("✅ Status Code: ${response.statusCode}");

      if (response.statusCode >= 200 && response.statusCode < 400) {
        Get.back();
        SnackbarHelper.showSuccess("Server Online ✅\n$baseUrl");
      } else {
        if (Get.isDialogOpen ?? false) Get.back();
        Get.snackbar(
          "Server Error ⚠️",
          "Status code: ${response.statusCode}",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      debugPrint("❌ Error: $e");

      if (e is TimeoutException) {
        Get.back();
        Get.snackbar(
          "Timeout ⏰",
          "Server terlalu lama merespon",
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      } else if (e is SocketException) {
        Get.back();
        Get.snackbar(
          "No Connection ❌",
          "Tidak bisa terhubung ke server",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      } else {
        Get.back();
        Get.snackbar(
          "Error ❌",
          "Terjadi kesalahan",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } finally {
      if (Get.isDialogOpen ?? false) {
        Get.back();
      }
    }
  }

}