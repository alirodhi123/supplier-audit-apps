import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get/get_core/src/get_main.dart';
import 'package:supplier_audit_apps/controllers/dashboard_controller.dart';
import 'package:supplier_audit_apps/controllers/questionnaire_controller.dart';
import 'package:supplier_audit_apps/widgets/widgets_quest/custom_upload_image_quest.dart';
import 'package:supplier_audit_apps/models/questionnaire_model.dart';
import 'package:supplier_audit_apps/widgets/widgets_quest/custom_view_image_quest.dart';

class QuestionnaireCard extends StatefulWidget {
  final int index;
  final String questionIndo;
  final String questionEng;
  final String answer;
  final String ketEvidence;
  final int idQuestLine;
  final int idQuestLaraLine;
  final int idOdoo;
  final int idLara;
  final String photoPath;
  final List<String>? photoPaths;
  final int isSynced;
  final int isImageEvidence;
  final VoidCallback? onTap;
   // ✅ Tambahkan final questModel
  final Questionnaire questModel;
  

  const QuestionnaireCard({
    super.key,
    required this.index,
    required this.questionIndo,
    required this.questionEng,
    required this.answer,
    required this.ketEvidence,
    required this.idQuestLine,
    required this.idQuestLaraLine,
    required this.idOdoo,
    required this.idLara,
    required this.photoPath,
    required this.photoPaths,
    required this.questModel,
    required this.isSynced,
    required this.isImageEvidence,
    this.onTap,
  });


  
  
  @override
  State<QuestionnaireCard> createState() => _QuestionnaireCardState();
}

class _QuestionnaireCardState extends State<QuestionnaireCard> {
  late String photoPath;
  List<String>? photoPaths;
  

  @override
  void initState() {
    super.initState();
    photoPath = widget.photoPath;
    photoPaths = widget.photoPaths;
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<QuestionnaireController>();
    
    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Nomor lingkaran di kiri
          Container(
            width: 40,
            alignment: Alignment.topCenter,
            child: Container(
              width: 28,
              height: 28,
              decoration: const BoxDecoration(
                color: Color(0xFF37BC7D),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                '${widget.index}',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Card full horizontal
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 5),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 70% Pertanyaan Bindo + Bing
                    Expanded(
                      flex: 7,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(12), // optional, biar efek ripple bagus
                        onTap: () {
                          // Panggil popup dan tunggu hasilnya
                          
                          final controller = Get.find<QuestionnaireController>();
                          controller.viewQuestImage(widget.questModel);
                          
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                widget.questionIndo,
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.questionEng,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontStyle: FontStyle.italic,
                                  color: Colors.black87,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              const SizedBox(height: 8),

                              /// Row: ID quest + photo badge
                              Row(
                                children: [
                                  _lockLabel(widget.idQuestLaraLine),
                                  const SizedBox(width: 8),

                                  // photoBadge(isImageEvidence: widget.isImageEvidence),
                                  photoBadge(
                                    isImageEvidence: (widget.photoPaths != null && widget.photoPaths!.isNotEmpty) ? 1 : 0,
                                  ),

                                  const SizedBox(width: 8),

                                  syncedBadge(isSynced: widget.isSynced),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),


                    // 20% Yes/No
                    Expanded(
                      flex: 2,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            widget.answer.isEmpty ? "-" : widget.answer,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: widget.answer == "Yes"
                                  ? const Color(0xFF37BC7D)
                                  : widget.answer == "No"
                                      ? Colors.red
                                      : const Color.fromARGB(255, 134, 134, 134),
                              fontFamily: 'Poppins',
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 10% Tombol foto
                    Expanded(
                      flex: 1,
                      child: InkWell(
                        onTap: () async {
                            // Ambil model asli dari parent / list
                          // await AddImageQuestPopup.show(
                          //   context,
                          //   questToEdit: widget.questModel, // pakai model asli
                          // );

                          await controller.setActiveQuest(widget.questModel.id ?? 0);


                          final updatedPhotoPath = await AddImageQuestPopup.show(
                            context,
                            questToEdit: widget.questModel,
                          );

                          if (updatedPhotoPath != null) {
                            setState(() {
                              photoPath = updatedPhotoPath; // 🔥 badge langsung update
                            });
                          }

                        },


                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFF37BC7D),
                            borderRadius: const BorderRadius.only(
                              topRight: Radius.circular(20),
                              bottomRight: Radius.circular(20),
                            ),
                          ),
                          child: const Center(
                            child: Icon(
                              Icons.add_a_photo,
                              color: Colors.white,
                              size: 24,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _lockLabel(Object? value) {
    String text = "-";
    if (value != null) {
      final v = value.toString().trim();
      if (v.isNotEmpty && v != "0" && v.toLowerCase() != "null") {
        text = v;
      }
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.grey.shade100,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.vpn_key_outlined,
            size: 14,
            color: Colors.grey,
          ),
          const SizedBox(width: 4),
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              fontFamily: 'Poppins',
              color: Color.fromARGB(255, 139, 139, 139),
            ),
          ),
        ],
      ),
    );
  }

  /// PHOTO BADGE persis seperti ImprovementIssueCard
  // Widget photoBadge() {
  //   final hasPhoto = photoPath.isNotEmpty;
  //   return Container(
  //     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
  //     decoration: BoxDecoration(
  //       color: hasPhoto
  //           ? const Color(0xFF37BC7D).withOpacity(0.12)
  //           : Colors.grey.withOpacity(0.15),
  //       borderRadius: BorderRadius.circular(20),
  //     ),
  //     child: Row(
  //       mainAxisSize: MainAxisSize.min,
  //       children: [
  //         Icon(
  //           hasPhoto ? Icons.camera_alt_rounded : Icons.block,
  //           size: 14,
  //           color: hasPhoto ? const Color(0xFF37BC7D) : Colors.grey,
  //         ),
  //         const SizedBox(width: 4),
  //         Text(
  //           hasPhoto ? "Photo" : "No Photo",
  //           style: TextStyle(
  //             fontSize: 11,
  //             fontWeight: FontWeight.w600,
  //             fontFamily: 'Poppins',
  //             color: hasPhoto ? const Color(0xFF37BC7D) : Colors.grey,
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  Widget photoBadge({required int isImageEvidence}) {
    final hasPhoto = isImageEvidence == 1;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: hasPhoto
            ? const Color(0xFF37BC7D).withOpacity(0.12)
            : Colors.grey.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            hasPhoto ? Icons.camera_alt_rounded : Icons.block,
            size: 14,
            color: hasPhoto ? const Color(0xFF37BC7D) : Colors.grey,
          ),
          const SizedBox(width: 4),
          Text(
            hasPhoto ? "Photo" : "No Photo",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
              color: hasPhoto ? const Color(0xFF37BC7D) : Colors.grey,
            ),
          ),
        ],
      ),
    );
  }



  Widget syncedBadge({required int isSynced}) {
    if (isSynced != 1) return const SizedBox.shrink(); // tidak tampil kalau 0

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(
            Icons.check_circle_outline,
            size: 14,
            color: Colors.blue,
          ),
          SizedBox(width: 4),
          Text(
            "Synced",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              fontFamily: 'Poppins',
              color: Colors.blue,
            ),
          ),
        ],
      ),
    );
  }




}
