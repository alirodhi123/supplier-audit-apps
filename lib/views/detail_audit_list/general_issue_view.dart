import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supplier_audit_apps/controllers/general_controller.dart';
import 'package:supplier_audit_apps/widgets/widgets_general/custom_add_general_issues.dart';
import 'package:supplier_audit_apps/widgets/widgets_general/custom_edit_general_issues.dart';
import 'package:supplier_audit_apps/widgets/widgets_general/custom_general_issue_card.dart';

class GeneralIssuePage extends StatelessWidget {
  const GeneralIssuePage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(GeneralIssueController());

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [

          // LIST
          Obx(() => ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: controller.generalList.length,
            itemBuilder: (_, i) {
              final item = controller.generalList[i];

              return GeneralIssueCard(
                number: i + 1,
                dateTime: item.createdAt ?? DateTime.now(),
                keterangan: item.keterangan,
                photoPath: item.photoPath,
                createdBy: item.createdBy,
                isSynced: item.isSynced,
                idGeneralLaraLine: item.idGeneralLaraLine ?? 0,
                onTapCard: () {
                  controller.viewItem(item);
                },
                onEdit: () async {
                  await GeneralIssuePopupEdit.showEdit(context, item);
                  print("🟡 showEdit selesai, mulai loadGeneralIssues");
                  await controller.loadGeneralIssues();
                  print("🟡 loadGeneralIssues selesai");
                },
                onDelete: () {
                  if (item.id != null) {
                    controller.confirmDelete(context, item.id!);
                  }
                },
              );
            },
          )),

          // FLOATING BUTTON
          Positioned(
            bottom: 60,
            right: 45,
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(50),
                onTap: () async {
                  controller.resetForm();
                  await GeneralIssuePopup.show(context);
                  await controller.loadGeneralIssues(); // ← refresh setelah popup tutup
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