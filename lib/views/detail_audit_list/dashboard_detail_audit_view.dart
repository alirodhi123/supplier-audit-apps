import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supplier_audit_apps/controllers/audit_detail_controller.dart';
import 'package:supplier_audit_apps/controllers/general_controller.dart';
import 'package:supplier_audit_apps/controllers/improvement_controller.dart';
import 'package:supplier_audit_apps/controllers/questionnaire_controller.dart';
import 'package:supplier_audit_apps/controllers/session_controller.dart';
import 'package:supplier_audit_apps/models/dashboard_audit_model.dart';
import 'package:supplier_audit_apps/services/session_service.dart';
import 'package:supplier_audit_apps/views/detail_audit_list/detail_information_view.dart';
import 'package:supplier_audit_apps/views/detail_audit_list/general_issue_view.dart';
import 'package:supplier_audit_apps/views/detail_audit_list/improvement_issues_view.dart';
import 'package:supplier_audit_apps/views/detail_audit_list/questionnaire_view.dart';
import 'package:supplier_audit_apps/widgets/custom_loading_dialog.dart';
import 'package:supplier_audit_apps/widgets/custom_logout.dart';
import 'package:supplier_audit_apps/widgets/custom_sync_dialog.dart';
import 'package:supplier_audit_apps/widgets/custom_upload_odoo_button.dart';

class AuditDetailPage extends StatelessWidget {
  const AuditDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final AuditItem item = Get.arguments as AuditItem;
    final menuController = Get.put(AuditDetailController());
    final improvementController = Get.put(ImprovementIssuesController());

    final menus = [
      _MenuItem(label: "Detail Info", icon: Icons.info_outline, route: '/detail_info'),
      _MenuItem(label: "Questionnaire", icon: Icons.question_answer_rounded, route: '/questionnaire'),
      _MenuItem(label: "in General", icon: Icons.ballot_outlined, route: '/general_issue'),
      _MenuItem(label: "Improvement", icon: Icons.assignment_outlined, route: '/improvement_issues'),
    ];

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          // ================= APPBAR FIXED =================
          Container(
            height: 200,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                colors: [
                  Color(0xFF2D9966),
                  Color(0xFF37BC7D),
                  Color(0xFF31D492),
                ],
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Obx(() {
                      final activeIndex = menuController.activeIndex.value;

                      return Row(
                        children: [
                          Expanded(
                            child: Text(
                              item.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ),

                          if (activeIndex == 1) // Questionnaire
                            UploadOdooButton(
                              label: _getUploadLabel(activeIndex),
                              onTap: () async {
                                try {
                                  final c = Get.find<QuestionnaireController>();
                                  await c.uploadOdoo();

                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                    SyncSuccessDialog.show();
                                  });

                                } catch (e, s) {
                                  print("UPLOAD ERROR: $e");
                                  print(s);

                                  Get.snackbar(
                                    "Error",
                                    "Upload gagal",
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white,
                                  );
                                }
                              },
                            ),

                          if (activeIndex == 2) // General Issue
                            UploadOdooButton(
                              label: _getUploadLabel(activeIndex),
                              onTap: () async {
                                try {
                                  final c = Get.find<GeneralIssueController>();
                                  await c.uploadOdoo();

                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                    SyncSuccessDialog.show();
                                  });

                                } catch (e, s) {
                                  print("UPLOAD ERROR: $e");
                                  print(s);

                                  Get.snackbar(
                                    "Error",
                                    "Upload gagal",
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white,
                                  );
                                }
                              },
                            ),

                          if (activeIndex == 3) // Improvement
                            UploadOdooButton(
                              label: _getUploadLabel(activeIndex),
                              onTap: () async {
                                try {
                                  await improvementController.uploadOdoo();

                                  WidgetsBinding.instance.addPostFrameCallback((_) {
                                    SyncSuccessDialog.show();
                                  });

                                } catch (e, s) {
                                  print("UPLOAD ERROR: $e");
                                  print(s);

                                  Get.snackbar(
                                    "Error",
                                    "Upload gagal",
                                    backgroundColor: Colors.red,
                                    colorText: Colors.white,
                                  );
                                }
                              },
                            ),

                          if (activeIndex != 0) const SizedBox(width: 10),

                          const LogoutButton(),
                        ],
                      );
                    }),

                    const SizedBox(height: 5),
                    Row(
                      children: [
                        
                        Text(
                          item.vendorName, 
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w500,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // ================= TAB BAR FIXED =================
          Container(
            height: 80,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              border: Border(
                bottom: BorderSide(color: Colors.black.withOpacity(0.05)),
              ),
            ),
            child: Obx(() {
              final activeIndex = menuController.activeIndex.value;
              const tabCount = 4;

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: List.generate(tabCount, (index) {
                      final menu = menus[index];
                      final isActive = activeIndex == index;

                      return Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: () => menuController.changeMenu(index),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(height: 15),
                              Icon(
                                menu.icon,
                                size: 24,
                                color: isActive
                                    ? const Color(0xFF2D9966)
                                    : const Color.fromARGB(255, 160, 160, 160),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                menu.label,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isActive ? FontWeight.w600 : FontWeight.w500,
                                  color: isActive
                                      ? const Color(0xFF2D9966)
                                      : const Color.fromARGB(255, 167, 166, 166),
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),

                  // ================= UNDERLINE ANIMASI =================
                  AnimatedAlign(
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment(
                      -1 + activeIndex * (2 / (tabCount - 1)),
                      0,
                    ),
                    child: FractionallySizedBox(
                      widthFactor: 1 / tabCount, // 70% lebar tab
                      child: Container(
                        height: 3,
                        decoration: BoxDecoration(
                          color: const Color(0xFF2D9966),
                          borderRadius: BorderRadius.circular(99),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ),

          // ================= BODY DINAMIS =================
          Expanded(
            child: PageView(
              controller: menuController.pageController,
              onPageChanged: menuController.onSwipe,
              children: const [
                DetailInformationPage(),
                QuestionnaireListPage(),
                GeneralIssuePage(),
                ImprovementIssuesPage(),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ================= MENU MODEL =================

class _MenuItem {
  final String label;
  final IconData icon;
  final String route;

  _MenuItem({
    required this.label,
    required this.icon,
    required this.route,
  });
}

String _getUploadLabel(int index) {
  switch (index) {
    case 1:
      return "Upload Questionnaire";
    case 2:
      return "Upload General";
    case 3:
      return "Upload Improvement";
    default:
      return "Upload";
  }
}
