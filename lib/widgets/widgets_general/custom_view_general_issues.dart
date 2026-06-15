import 'dart:io';
import 'package:flutter/material.dart';
import 'package:supplier_audit_apps/models/general_model.dart';

class ViewGeneralIssueDialog extends StatelessWidget {
  final GeneralIssueItem issue;

  const ViewGeneralIssueDialog({
    super.key,
    required this.issue,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 30,
              offset: const Offset(0, 18),
            ),
          ],
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              /// TITLE
              const Center(
                child: Text(
                  "General Issue Detail",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    fontFamily: "Poppins",
                  ),
                ),
              ),

              const SizedBox(height: 28),

              /// KETERANGAN
              const Text(
                "Keterangan",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontFamily: "Poppins",
                ),
              ),

              const SizedBox(height: 8),

              Text(
                issue.keterangan,
                style: const TextStyle(
                  fontSize: 16,
                  fontFamily: "Poppins",
                ),
              ),

              const SizedBox(height: 26),

              /// CREATED BY
              const Text(
                "Created By",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontFamily: "Poppins",
                ),
              ),

              const SizedBox(height: 8),

              Text(
                issue.createdBy,
                style: const TextStyle(
                  fontSize: 16,
                  fontFamily: "Poppins",
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 24),

              /// PHOTO
              const Text(
                "Photo",
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey,
                  fontFamily: "Poppins",
                ),
              ),

              const SizedBox(height: 12),

              AspectRatio(
                aspectRatio: 4 / 3,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    color: Colors.grey.shade100,
                    child: issue.photoPath.isNotEmpty
                        ? Image.file(
                            File(issue.photoPath),
                            fit: BoxFit.contain,
                          )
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

              const SizedBox(height: 30),

              /// BUTTON
              Center(
                child: SizedBox(
                  width: 150,
                  height: 44,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF37BC7D),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Close",
                      style: TextStyle(
                        fontFamily: "Poppins",
                        fontWeight: FontWeight.w500,
                        color: Colors.white,
                      ),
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