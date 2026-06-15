import 'package:get/get.dart';
import 'package:supplier_audit_apps/odoo.dart';
import '../models/session_model.dart';
import '../services/session_service.dart';

class SessionController extends GetxController {
  final _prefs = PrefsService();
  Rx<SessionModel?> session = Rx<SessionModel?>(null);
  OdooService? odoo;


  @override
    void onInit() {
      super.onInit();
      init(); // jangan di main()
    }

  Future<void> init() async {
    try {
      await _prefs.init();

      final json = _prefs.getOdooSession();
      if (json == null) return;

      final password = await _prefs.getPassword();
      if (password == null) return;

      final s = SessionModel.fromJson(json, password);
      session.value = s;

      odoo = OdooService.fromSession(s);

      // auto register
      if (!Get.isRegistered<OdooService>()) {
        Get.put(odoo!, permanent: true);
      }

    } catch (e, st) {
      // 🔥 INI KUNCI UTAMANYA
      print('Session init failed (secure storage corrupt)');
      print(e);

      await _prefs.clear(); // ⬅️ WAJIB ADA
      session.value = null;
      odoo = null;
    }
  }



  Future<void> saveSession(SessionModel s) async {
    session.value = s;
    odoo = OdooService.fromSession(s);
    await _prefs.saveOdooSession(s.toJson(), s.password);
    // ✅ Pastikan OdooService diregister permanen
    if (!Get.isRegistered<OdooService>()) {
      Get.put(odoo!, permanent: true);
    }
  }

  // logout code imam
  // Future<void> logout() async {
  //   session.value = null;
  //   odoo = null;
  //   await _prefs.removeSession();
  // }

  Future<void> logout() async {
    // 1️⃣ Hapus state memory
    session.value = null;
    odoo = null;

    // 2️⃣ Hapus semua data local storage
    await _prefs.clear(); // ⬅️ PAKAI CLEAR, BUKAN removeSession

    // 3️⃣ Hapus OdooService dari GetX
    if (Get.isRegistered<OdooService>()) {
      Get.delete<OdooService>(force: true);
    }

    // 4️⃣ OPTIONAL: hapus controller lain kalau perlu
    // Get.delete<SomeController>(force: true);
  }

  bool get isLoggedIn => session.value != null;
}
