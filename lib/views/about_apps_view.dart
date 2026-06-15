import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supplier_audit_apps/controllers/dashboard_controller.dart';

class UserInfoPage extends GetView<DashboardController> {
  const UserInfoPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<DashboardController>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min, // biar tinggi sesuai isi
            children: [

              /// ===== TITLE =====
              const Text(
                "About Application",
                style: TextStyle(
                  color: Color(0xFF2D9966),
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 60),

              /// ===== CARD =====
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: _AboutCard(),
              ),

              const SizedBox(height: 28),

              /// 🔥 TOMBOL DI LUAR CARD
              Center(
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2D9966),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 225,
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  onPressed: () async {
                    // controller.testOdooConnection();
                    await controller.testPortalConnection(endpoint: "/api/health");
                  },
                  child: const Text(
                    "Test Portal Connection",
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Poppins",
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }





}

/// =================================================
/// 🔥 ABOUT CARD
/// =================================================
class _AboutCard extends GetView<DashboardController> {
  const _AboutCard();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600),
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
          ],
        ),

        /// 🔥 REACTIVE AREA
        child: Obx(() {
          final data = controller.model.value;

          String safe(String? val) {
            if (val == null || val.isEmpty) return "-";
            return val;
          }

          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [

              /// USER LOGIN
              _InfoRow(
                label: "User Login",
                value: safe(data.username),
                icon: Icons.person_outline,
              ),
              const _Divider(),

              /// DATABASE
              _InfoRow(
                label: "Database",
                value: safe(data.db),
                icon: Icons.storage_outlined,
              ),
              const _Divider(),

              /// HOST
              _InfoRow(
                label: "Host",
                // value: safe(data.host),
                value: "https://audit.ati.co.id",
                icon: Icons.dns_outlined,
              ),
              const _Divider(),

              /// APP VERSION
              const _InfoRow(
                label: "Versi Aplikasi",
                value: "v1.0.0",
                icon: Icons.android_rounded,
              ),
              const _Divider(),

              /// LAST UPDATE
              const _InfoRow(
                label: "Last Update",
                value: "05 Feb 2026",
                icon: Icons.update_outlined,
              ),
            ],
          );
        }),
      ),
    );
  }
}


/// =================================================
/// 🔥 INFO ROW
/// =================================================
class _InfoRow extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _InfoRow({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [

          /// ICON
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF2D9966).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              size: 18,
              color: const Color(0xFF2D9966),
            ),
          ),

          const SizedBox(width: 14),

          /// LABEL
          Expanded(
            flex: 4,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black54,
                fontFamily: "Poppins",
              ),
            ),
          ),

          /// VALUE
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2D9966),
                fontFamily: "Poppins",
              ),
            ),
          ),
        ],
      ),
    );
  }
}
 
 

/// Divider Soft
class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: 1,
      thickness: 0.6,
      color: Colors.grey.shade200,
    );
  }
}



