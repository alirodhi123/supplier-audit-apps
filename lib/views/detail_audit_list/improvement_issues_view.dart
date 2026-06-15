import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supplier_audit_apps/controllers/dashboard_controller.dart';
import 'package:supplier_audit_apps/controllers/improvement_controller.dart';
import 'package:supplier_audit_apps/widgets/widgets_issues/custom_add_improvement_issues.dart';
import 'package:supplier_audit_apps/widgets/widgets_issues/custom_edit_improvement_issues.dart';
import 'package:supplier_audit_apps/widgets/widgets_issues/custom_improvement_card_list.dart';

class ImprovementIssuesPage extends StatelessWidget {
  const ImprovementIssuesPage({super.key});
  

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ImprovementIssuesController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Obx(() => ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.issuesList.length,
            itemBuilder: (_, i) {
              final item = controller.issuesList[i];

              return ImprovementIssueCard(
                number: i + 1,
                dateTime: DateTime.now(),
                issues: item.issues,
                category: item.category,
                photoPath: item.photoPath,
                createdBy: item.createdBy,
                isSynced: item.isSynced,
                idIssuesLine: item.idIssuesLine ?? 0,
                idIssuesLaraLine: item.idIssuesLaraLine ?? 0,
                onTapCard: () {
                  controller.viewIssue(item);
                },
                onEdit: () {
                  IssuePopupp.showEdit(
                    context, item
                  );
                },
                onDelete: () {
                  if (item.id != null) {
                    controller.confirmDeleteIssue(context, item.id!);
                  }
                },
              );
            },
          )),


          // Custom Floating Button
          Positioned(
            bottom: 60,
            right: 45,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(50),
                onTap: () async {

                  final result = await IssuePopup.show(context);

                  // untuk update temuan di dashboard controller
                  if (result != null) {
                    Get.find<DashboardController>().fetchDashboardAudit();
                  }

                },


                child: Container(
                  width: 70,
                  height: 70,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF37BC7D),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.green.withOpacity(0.4),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.add, color: Colors.white, size: 36),
                ),
              ),
            ),
          ),
        ],
      ),
    );

  }
}


