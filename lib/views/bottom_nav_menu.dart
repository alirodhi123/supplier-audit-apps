import 'package:supplier_audit_apps/views/dashboard_audit_view.dart';
import 'package:curved_navigation_bar/curved_navigation_bar.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supplier_audit_apps/views/about_apps_view.dart';
import 'package:supplier_audit_apps/views/tes_image_picker.dart';
import '../controllers/dashboard_controller.dart';

class BottomNavMenu extends GetView<DashboardController> {
  final int initialIndex;

  final gradient = const LinearGradient(
    colors: [
      Color(0xFF2D9966), // hijau tua
      Color(0xFF2D9966), // hijau muda
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  const BottomNavMenu({Key? key, this.initialIndex = 0}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // set initial hanya sekali
    controller.tabIndex.value = initialIndex;

    return Obx(() => Scaffold(
          backgroundColor: const Color.fromARGB(255, 255, 255, 255),

          bottomNavigationBar: Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08), // halus
                  blurRadius: 20, // lembut
                  spreadRadius: 2,
                  offset: const Offset(0, -6), // shadow ke atas
                ),
              ],
            ),
            child: CurvedNavigationBar(
              index: controller.tabIndex.value,
              onTap: controller.changeTab,
              height: 60,
              backgroundColor: Colors.transparent, // ⬅️ penting
              color: Colors.white,
              buttonBackgroundColor: const Color(0xFF2D9966),
              animationDuration: const Duration(milliseconds: 300),
              items: [
                _buildNavItem(Icons.storage_sharp, "Audit List", 0),
                _buildNavItem(Icons.phonelink_setup_outlined, "About", 1),
                // _buildNavItem(Icons.warehouse, "Stuff Export", 2),
                // _buildNavItem(Icons.fire_truck, "Stuff Local", 3),
              ],
            ),
          ),

          // jika hanya pakai on tap saja
          // body: Container(
          //   color: const Color.fromARGB(255, 255, 255, 255),
          //   width: double.infinity,
          //   height: double.infinity,
          //   alignment: Alignment.center,
          //   child: _getSelectedWidget(controller.tabIndex.value),
          // ),

          body: Container(
            color: Colors.white,
            width: double.infinity,
            height: double.infinity,
            alignment: Alignment.center,
            child: PageView(
              controller: controller.pageController,
              onPageChanged: controller.onPageChanged,
              children: const [
                DashboardAuditPage(),
                UserInfoPage(),
                // CameraEditorPage(), // Tambahkan halaman editor
              ],
            ),
          ),

        ));
  }

  Widget _getSelectedWidget(int index) {
    switch (index) {
      case 0:
        return const DashboardAuditPage();
      case 1:
        return const UserInfoPage();
      // case 2:
      //   return const CameraEditorPage();
      // case 3:
      //   return const AuditListPage();
      default:
        return DashboardAuditPage();
    }
  }

  Widget _buildNavItem(IconData icon, String label, int itemIndex) {
    final isSelected = controller.tabIndex.value == itemIndex;

    return Padding(
      padding: EdgeInsets.only(top: isSelected ? 0 : 10),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          isSelected
              ? Container(
                  padding: const EdgeInsets.all(10),
                  decoration:  BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: gradient,
                  ),
                  child: Icon(icon, size: 25, color: Colors.white),
                )
              : Icon(icon, size: 20, color: const Color.fromARGB(255, 160, 158, 158)),
          if (!isSelected)
            Text(
              label,
              style: const TextStyle(
                color: Color.fromARGB(255, 114, 114, 114),
                fontSize: 14,
              ),
            ),
        ],
      ),
    );
  }
}
