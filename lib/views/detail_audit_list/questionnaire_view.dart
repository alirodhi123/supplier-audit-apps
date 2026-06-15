import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supplier_audit_apps/controllers/questionnaire_controller.dart';
import 'package:supplier_audit_apps/models/questionnaire_model.dart';
import 'package:supplier_audit_apps/widgets/widgets_quest/custom_quest_card_list.dart';

class QuestionnaireListPage extends StatelessWidget {
  const QuestionnaireListPage({super.key});

  @override
  Widget build(BuildContext context) {

    final controller = Get.put(QuestionnaireController());

    return Obx(() {

      if (controller.questions.isEmpty) {
        return const Center(child: Text("Tidak ada data questionnaire"));
      }

      return ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: controller.questions.length,

        /// 🔥 JARAK ANTAR ITEM GLOBAL
        separatorBuilder: (_, __) => const SizedBox(height: 10),

        itemBuilder: (context, index) {

          final q = controller.questions[index];

          final isCategory =
            (q["is_category"] == 1 ||
            q["is_category"] == true ||
            q["is_category"] == "1");


          /// ================= CATEGORY =================
          if (isCategory) {
            return Padding(
              padding: const EdgeInsets.only(top: 20), // jarak atas saja
              child: Text(
                q["category_klausul_name"] ?? "",
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                  color: Color(0xFF2E7D32),
                ),
              ),
            );
          }

          /// ================= QUESTION =================
          final quest = Questionnaire.fromMap(q);
          return QuestionnaireCard(
            index: q["no_klausul"],
            questionIndo: q["sub_klausul_indo"] ?? "",
            questionEng: q["sub_klausul_eng"] ?? "",
            idQuestLine: q["id_quest_line"] ?? 0,
            idQuestLaraLine: q["id_quest_lara_line"] ?? 0,
            idOdoo: q["id_odoo"] ?? 0,
            idLara: q["id_lara"] ?? 0,
            isSynced: q["is_synced"] ?? 0,
            isImageEvidence: q["is_image_evidence"] ?? 0,
            answer: q["answer"] ?? "",
            ketEvidence: q["ket_evidence"] ?? "",
            photoPath: q["photo_path"] ?? "",
            photoPaths: quest.photoPaths,
            questModel: quest,
          );
        },
      );
    });
  }
}



