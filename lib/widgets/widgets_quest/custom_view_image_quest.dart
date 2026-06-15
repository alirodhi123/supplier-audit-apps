import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supplier_audit_apps/models/questionnaire_model.dart';

class ViewImageDialog extends StatelessWidget {
  final Questionnaire quest;

  const ViewImageDialog({super.key, required this.quest});

  @override
  Widget build(BuildContext context) {
    // final hasPhoto = (quest.photoPath ?? '').isNotEmpty;
    // final photoFile = hasPhoto ? File(quest.photoPath!) : null;

    final hasSinglePhoto = (quest.photoPath ?? '').isNotEmpty;
    final hasMultiPhoto = quest.photoPaths != null && quest.photoPaths!.isNotEmpty;

    final photoFile = hasSinglePhoto ? File(quest.photoPath!) : null;
    final multiFiles = hasMultiPhoto
        ? quest.photoPaths!.map((e) => File(e)).toList()
        : [];

    final question = quest.questionIndo ?? "";
    final answer = quest.answer ?? "";
    final ketEvidence = quest.ketEvidence ?? "";

    return Stack(
      children: [
        // ================= Background blur + text =================
        BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
          child: Container(
            color: Colors.black.withOpacity(0.25),
            alignment: Alignment.center,
            child: Text(
              "VIEWING PHOTO",
              style: TextStyle(
                fontSize: 40,
                fontWeight: FontWeight.bold,
                color: Colors.white.withOpacity(0.3),
                letterSpacing: 2,
              ),
            ),
          ),
        ),

        // ================= Center popup dialog =================
        Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.85,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "View Evidence Photo",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Photo attached for this question",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      color: Colors.black54,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Question label
                  const Text(
                    "Question:",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    question.isNotEmpty ? question : "-",
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Answer label
                  const Text(
                    "Answer:",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    answer.isNotEmpty ? answer : "-",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: answer.toLowerCase() == "yes"
                          ? const Color(0xFF37BC7D)
                          : answer.toLowerCase() == "no"
                              ? Colors.red
                              : Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Photo preview
                  AspectRatio(
                    aspectRatio: 4 / 3,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        color: Colors.grey.shade100,

                        // 🔥 PRIORITAS MULTI IMAGE
                        child: hasMultiPhoto
                            ? PageView.builder(
                                itemCount: multiFiles.length,
                                itemBuilder: (context, index) {
                                  return Stack(
                                    children: [
                                      Positioned.fill(
                                        child: Image.file(
                                          multiFiles[index],
                                          fit: BoxFit.contain,
                                        ),
                                      ),

                                      // 🔥 INDICATOR (1/3, 2/3, dst)
                                      Positioned(
                                        bottom: 8,
                                        right: 8,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: Colors.black54,
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            "${index + 1}/${multiFiles.length}",
                                            style: const TextStyle(
                                              color: Colors.white,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              )

                            // 🔥 FALLBACK SINGLE IMAGE
                            : hasSinglePhoto
                                ? Image.file(photoFile!, fit: BoxFit.contain)

                                // 🔥 NO IMAGE
                                : Center(
                                    child: Icon(
                                      Icons.image_not_supported_outlined,
                                      size: 50,
                                      color: Colors.grey.shade400,
                                    ),
                                  ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  const Text(
                    "Keterangan Evidence:",
                    style: TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    ketEvidence.isNotEmpty ? ketEvidence : "-",
                    style: const TextStyle(
                      fontFamily: 'Poppins',
                      fontSize: 14,
                      color: Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Close button
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF37BC7D),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 32, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          "Close",
                          style: TextStyle(
                            fontFamily: 'Poppins',
                            fontSize: 14,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
