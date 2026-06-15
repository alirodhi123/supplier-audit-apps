import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supplier_audit_apps/services/background_service.dart';
import 'package:supplier_audit_apps/odoo.dart';

class SyncController extends GetxController {
  final BackgroundService service;

  SyncController(OdooService odoo)
      : service = BackgroundService(odoo);

  Future<bool> startSync() async {
    _showSyncDialog();

    try {
      await service.syncDataOdooAllInput();
      _closeDialog();

      _showResultDialog(
        title: "Sinkronisasi Berhasil",
        message: "Data berhasil disinkronisasi",
        isSuccess: true,
      );

      return true;
    } catch (e) {
      _closeDialog();

      _showResultDialog(
        title: "Sinkronisasi Gagal",
        message: "Gagal mengambil data.\nSilakan login ulang.",
        isSuccess: false,
      );

      return false;
    }
  }

  void _showSyncDialog() {
    Get.dialog(
      barrierDismissible: false,
      Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  void _closeDialog() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }

  void _showResultDialog({
    required String title,
    required String message,
    required bool isSuccess,
  }) {
    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Get.back();
              // if (!isSuccess) {
              //   Get.offAllNamed('/login');
              // }
            },
            child: const Text("OK"),
          )
        ],
      ),
    );
  }
}
