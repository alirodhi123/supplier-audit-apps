// import 'package:defrost_apps/controllers/data_login_controller.dart';
import 'dart:io';
import 'dart:ui';

import 'package:supplier_audit_apps/controllers/session_controller.dart';
import 'package:supplier_audit_apps/controllers/sync_controller.dart';
import 'package:supplier_audit_apps/models/login_model.dart';
import 'package:supplier_audit_apps/models/session_model.dart';
import 'package:supplier_audit_apps/services/background_service.dart';
import 'package:supplier_audit_apps/services/db_helper.dart';
// import 'package:defrost_apps/services/security_services.dart';
import 'package:supplier_audit_apps/services/session_service.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import 'package:supplier_audit_apps/odoo.dart';
import 'package:lottie/lottie.dart';
import 'package:supplier_audit_apps/services/sync_flag_service.dart';
import 'package:supplier_audit_apps/widgets/custom_snackbar.dart';
import 'package:supplier_audit_apps/widgets/custom_loading_dialog.dart';
import 'package:supplier_audit_apps/widgets/custom_sync_animation.dart';
import 'package:supplier_audit_apps/widgets/custom_sync_dialog.dart';

class LoginController extends GetxController {

  late Rx<LoginModel> model = LoginModel(
    host    : sessionService.getHost(), 
    db      : sessionService.getDb(),
    username: sessionService.getUsername(),
    password: sessionService.getPass(),
  ).obs;

  final host = "https://sis.ati.co.id";
  // final host = "http://sis.ati.co.id:8038";
  final db = "PT_ATI";
  // final db = "test";


  final RxBool loading = false.obs;
  bool _isDialogOpen = false;

  PrefsService sessionService = Get.find();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  

  @override
  void onInit() {
    super.onInit();
    usernameController.text = "";
    passwordController.text = "";
  }

  Future<OdooService?> login(String username, String password) async {
    final sessionController = Get.find<SessionController>();
    try {
      final service = OdooService(
        host: host,
        db: db,
        username: username,
        password: password,
      );

      final loggedService = await service.login();

      if (loggedService.uid == null) return null;

      // 🔹 Ambil group role user dari Odoo
      // final role = await loggedService.getGroupRole(loggedService.uid!);
      // print("👤 Role user dari Odoo: $role");

      // 🔹 Ambil nama user dari Odoo (function buatanmu)
      // final namaUser = await loggedService.getNamaUser(loggedService.uid!);
      // print("👤 Nama User dari Odoo: $namaUser");

      // final factory = await loggedService.getFactory(loggedService.uid!);
      // print("👤 Nama User dari Odoo: $factory");

      // 🔹 Simpan session ke model
      final session = SessionModel(
        host: host,
        db: db,
        username: username,
        password: password,
        uid: loggedService.uid!,
        // role: role ?? '',
        // namauser: namaUser ?? '',
        // factory: factory ?? '',   // ⬅️ tambahkan ini
      );
      await sessionController.saveSession(session);

      if (!Get.isRegistered<OdooService>()) {
        Get.put(loggedService, permanent: true);
      }
      return loggedService;
    } on SocketException {
      rethrow;
    } catch (e) {
      if (e.toString().contains("TimeoutException")) {
        throw const SocketException("Koneksi ke Odoo timeout");
      }
      return null;
    }
  }

  Future<void> handleLogin() async {
    // Tambahkan di sini 👇 sebelum sync data baru
    // 🔥 TUTUP KEYBOARD DULU
    Get.focusScope?.unfocus();

    
    final username = usernameController.text.trim();
    final password = passwordController.text.trim();


    loading.value = true;
    // INI LOADING JAM PASIR
    // ModernLoading.show(message: "Login...");

    try {
      final loggedService = await login(username, password);
      closeLoadingDialog();
      

      if (loggedService != null) {

        /// ================= SYNC =================
        final syncController = Get.put(SyncController(loggedService));

        // show animasi kucing
        // SyncDialog.showSyncDialog();
        // loading jam pasir
        ModernLoading.show();

        try {
          await DBHelper.instance.deleteOldData();
          // final masterController = Get.put(MasterController());
          // await masterController.syncMasters(loggedService);
          // final success = await syncController.startSync();
          final backgroundService = Get.put(BackgroundService(loggedService), permanent: true,);
          backgroundService.init(loggedService);
          await backgroundService.syncDataOdooAllInput();

          // if (!success) {
          //   // SyncController sudah tampilkan popup gagal
          //   return;
          // }
          
          // close sync dialog dan back to login
          // SyncDialog.closeSyncDialog();
          ModernLoading.close();
          
          // USERNAME SIMPAN KE PREF
          model.value.username = username;
          model.value.db = db;
          model.value.host = host;
          saveToPref();

          // ✅ SET FLAG
          SyncFlag.showSuccessPopup = true;

          // MOVE TO DASHBOARD
          Get.offAllNamed("/dashboard");


          // jalankan pop up sync success
          WidgetsBinding.instance.addPostFrameCallback((_) {
            SyncSuccessDialog.show();
          });

        // jika gagal sync
        } catch (e) {
          // remove session
          final session = Get.find<SessionController>();
          await session.logout();
          // close animasi jam pasir
          // ModernLoading.close();

          // close sync dialog dan back to login
          // SyncDialog.closeSyncDialog();
          ModernLoading.close();
          SyncFailedDialog.show(
            message: "Gagal mengambil data Audit",
          );
          
          

          // SnackbarHelper.showError("Gagal saat sinkronisasi.\nSilakan login ulang");
        }
      } else {
        // ModernLoading.close();
        SnackbarHelper.showError("Username atau password salah");
        
      }
    } finally {
      loading.value = false;
    }
  }



  void closeLoadingDialog() {
    if (_isDialogOpen && (Get.isDialogOpen ?? false)) {
      Get.back();
      _isDialogOpen = false;
    }
  }


  void saveToPref() {
    sessionService.setHost(model.value.host);
    sessionService.setDb(model.value.db);
    sessionService.setUsername(model.value.username);
    sessionService.setPass(model.value.password);

  }  



}


