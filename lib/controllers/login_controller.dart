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
  late final BackgroundService backgroundService;
  PrefsService sessionService = Get.find();

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  

  @override
  void onInit() {
    super.onInit();
    usernameController.text = "";
    passwordController.text = "";
  }

  // Future<OdooService?> login(String username, String password) async {
  //   final sessionController = Get.find<SessionController>();
  //   try {
  //     final service = OdooService(
  //       host: host,
  //       db: db,
  //       username: username,
  //       password: password,
  //     );

  //     final loggedService = await service.login();

  //     if (loggedService.uid == null) return null;

  //     // 🔹 Ambil group role user dari Odoo
  //     // final role = await loggedService.getGroupRole(loggedService.uid!);
  //     // print("👤 Role user dari Odoo: $role");

  //     // 🔹 Ambil nama user dari Odoo (function buatanmu)
  //     // final namaUser = await loggedService.getNamaUser(loggedService.uid!);
  //     // print("👤 Nama User dari Odoo: $namaUser");

  //     // final factory = await loggedService.getFactory(loggedService.uid!);
  //     // print("👤 Nama User dari Odoo: $factory");

  //     // 🔹 Simpan session ke model
  //     final session = SessionModel(
  //       host: host,
  //       db: db,
  //       username: username,
  //       password: password,
  //       uid: loggedService.uid!,
  //       // role: role ?? '',
  //       // namauser: namaUser ?? '',
  //       // factory: factory ?? '',   // ⬅️ tambahkan ini
  //     );
  //     await sessionController.saveSession(session);

  //     if (!Get.isRegistered<OdooService>()) {
  //       Get.put(loggedService, permanent: true);
  //     }
  //     return loggedService;
  //   } on SocketException {
  //     rethrow;
  //   } catch (e) {
  //     if (e.toString().contains("TimeoutException")) {
  //       throw const SocketException("Koneksi ke Odoo timeout");
  //     }
  //     return null;
  //   }
  // }

  
  // HANDLE LOGIN CEK KE ODOO
  // Future<void> handleLogin() async {
  //   Get.focusScope?.unfocus();

  //   final username = usernameController.text.trim();

  //   if (username.isEmpty) {
  //     SnackbarHelper.showError("Username tidak boleh kosong");
  //     return;
  //   }

  //   loading.value = true;

  //   try {
  //     ModernLoading.show();

  //     try {
        
  //       await DBHelper.instance.deleteOldData();

  //       // ❌ BYPASS LOGIN ODOO (TIDAK DIPAKAI)
  //       // final loggedService = await login(username, password);

  //       final service = OdooService(
  //         host: host,
  //         db: db,
  //         username: "admin",   // 🔴 GANTI sesuai user kamu
  //         password: "mis1.anekatuna",   // 🔴 GANTI sesuai password
  //       );

  //       final loggedService = await service.login();

  //       if (loggedService.uid == null) {
  //         throw Exception("Login Odoo gagal");
  //       }

  //       // ✅ SIMPAN SESSION PALSU (LOCAL ONLY)
  //       final sessionController = Get.find<SessionController>();
  //       final session = SessionModel(
  //         host: host,
  //         db: db,
  //         username: service.username!,
  //         password: service.password!,
  //         uid: loggedService.uid!,
  //       );
  //       await sessionController.saveSession(session);

  //       // 🔥 4. REGISTER KE GETX (BIAR GLOBAL)
  //       if (!Get.isRegistered<OdooService>()) {
  //         Get.put(loggedService, permanent: true);
  //       } else {
  //         Get.replace<OdooService>(loggedService);
  //       }

  //       // SIMPAN PREF
  //       model.value.username = username;
  //       model.value.db = db;
  //       model.value.host = host;
  //       saveToPref();

  //       ModernLoading.close();

  //       SyncFlag.showSuccessPopup = true;

  //       Get.offAllNamed("/dashboard");

  //       WidgetsBinding.instance.addPostFrameCallback((_) {
  //         SyncSuccessDialog.show();
  //       });

  //     } catch (e) {
  //       final session = Get.find<SessionController>();
  //       await session.logout();

  //       ModernLoading.close();

  //       SyncFailedDialog.show(
  //         message: "Gagal mengambil data Audit",
  //       );
  //     }

  //   } finally {
  //     loading.value = false;
  //   }
  // }

  // HANDLE LOGIN VERSI SEDERHANA (TANPA ODOO, LANGSUNG SIMPAN SESSION LOKAL)
  Future<void> handleLogin() async {
    Get.focusScope?.unfocus();

    final username = usernameController.text.trim();

    if (username.isEmpty) {
      SnackbarHelper.showError("Username tidak boleh kosong");
      return;
    }

    loading.value = true;

    try {
      ModernLoading.show();

      // ✅ SIMPAN SESSION LOKAL (tanpa cek Odoo)
      final sessionController = Get.find<SessionController>();
      final session = SessionModel(
        host: host,
        db: db,
        username: username,
        password: "",   // kosong, tidak dipakai
        uid: 1,         // uid statis, sesuaikan jika perlu
      );
      await sessionController.saveSession(session);

      // SIMPAN PREF
      model.value.username = username;
      model.value.db = db;
      model.value.host = host;
      saveToPref();

      ModernLoading.close();

      SyncFlag.showSuccessPopup = true;

      Get.offAllNamed("/dashboard");

      WidgetsBinding.instance.addPostFrameCallback((_) {
        SyncSuccessDialog.show();
      });

    } catch (e) {
      ModernLoading.close();

      SyncFailedDialog.show(
        message: "Gagal login, silakan coba lagi.",
      );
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


