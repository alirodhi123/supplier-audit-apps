import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supplier_audit_apps/models/dashboard_audit_model.dart';
import 'package:supplier_audit_apps/services/db_helper.dart';

class AuditDetailController extends GetxController {
  /// ===============================
  /// DATA
  /// ===============================

  final questions = <Map<String, dynamic>>[].obs;
  final findings = <Map<String, dynamic>>[].obs;

  /// ===============================
  /// TEXT CONTROLLERS (READ ONLY)
  /// ===============================

  final name = TextEditingController();
  final vendorNo = TextEditingController();
  final vendorName = TextEditingController();
  final status = TextEditingController();
  final tglAudit = TextEditingController();
  final alamat = TextEditingController();
  final penanggungJawab = TextEditingController();
  final email = TextEditingController();
  final telepon = TextEditingController();
  final produkJasa = TextEditingController();
  final laki = TextEditingController();
  final perempuan = TextEditingController();
  final totalKaryawan = TextEditingController();
  final idOdoo = TextEditingController();


  /// ===============================
  /// UI STATE
  /// ===============================

  final activeIndex = 0.obs;
  final PageController pageController = PageController();

  /// ===============================
  /// IDENTIFIER
  /// ===============================

  int? currentScanId;

  /// ===============================
  /// LIFECYCLE
  /// ===============================

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    
    if (args is AuditItem) {
      loadFromArguments(args);
    } else {
      debugPrint("⚠️ AuditDetailController: invalid argument");
    }
  }

  @override
  void onClose() {
    name.dispose();
    vendorNo.dispose();
    vendorName.dispose();
    pageController.dispose();
    super.onClose();
  }

  /// ===============================
  /// APP BAR / PAGE VIEW
  /// ===============================

  void changeMenu(int index) {
    activeIndex.value = index;
    pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
    );
  }

  void onSwipe(int index) {
    activeIndex.value = index;
  }

  /// ===============================
  /// LOAD DATA
  /// ===============================

  Future<void> loadFromArguments(AuditItem data) async {
    try {
      currentScanId = data.id;

      if (currentScanId == null) return;

      /// 🔹 Audit Header
      final rec = await DBHelper.instance.getAuditById(currentScanId!);
      if (rec != null) {
        name.text = rec["name"] ?? "";
        vendorNo.text = rec["vendor_no"] ?? "";
        vendorName.text = rec["vendor_name"] ?? "";
        status.text = rec["status"] ?? "";
        tglAudit.text = rec["tgl_audit"] ?? "";
        alamat.text = rec["alamat"] ?? "";
        penanggungJawab.text = rec["penanggung_jawab_data"] ?? "";
        email.text = rec["email"] ?? "";
        telepon.text = rec["telepon"] ?? "";
        produkJasa.text = rec["produk_jasa"] ?? "";
        laki.text = rec["laki"]?.toString() ?? "";
        perempuan.text = rec["perempuan"]?.toString() ?? "";
        totalKaryawan.text = rec["total_karyawan"]?.toString() ?? "";
        idOdoo.text = rec["id_odoo"]?.toString() ?? "";

      }

      print("▶️ AuditItem masuk");
      print("ID         : ${data.id}");
      print("Name       : ${data.name}");
      print("ID ODOO    : ${data.idOdoo}");
      print("Vendor No  : ${data.vendorNo}");
      print("status     : ${data.status}");
      print("tgl_audit  : ${data.tglAudit}");
      print("alamat     : ${data.alamat}");
      print("pjawab     : ${data.penanggungJawab}");
      print("email      : ${data.email}");
      print("telp       : ${data.telepon}");
      print("produk     : ${data.produkJasa}");
      print("laki       : ${data.laki}");
      print("perempun   : ${data.perempuan}");
      print("total_kary : ${data.totalKaryawan}");

      /// 🔹 Questions
      // final questionData = await DBHelper.instance.database.then(
      //   (db) => db.query(
      //     "quest_line",
      //     where: "supplier_audit_id = ?",
      //     whereArgs: [currentScanId],
      //   ),
      // );
      // questions.assignAll(questionData);

      update();

    } catch (e) {
      debugPrint("❌ loadFromArguments error: $e");
    }
  }
}
