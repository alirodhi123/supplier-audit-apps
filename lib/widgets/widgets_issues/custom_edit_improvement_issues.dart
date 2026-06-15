import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_editor_plus/image_editor_plus.dart';

import 'package:supplier_audit_apps/controllers/improvement_controller.dart';
import 'package:supplier_audit_apps/models/improvement_model.dart';

class IssuePopupp {

  static Future<void> showEdit(
    BuildContext context,
    ImprovementModel issue,
  ) async {

    final controller = Get.find<ImprovementIssuesController>();

    /// ✅ Load Existing Value (WAJIB JANGAN DIUBAH)
    controller.editingIssue = issue;
    controller.issues.text = issue.issues;
    controller.selectedCategory.value = issue.category;

    if (issue.photoPath.isNotEmpty) {
      controller.image = XFile(issue.photoPath);
    }

    Uint8List? editedImage = controller.editedImageTemp;
    XFile? image;
    final ImagePicker picker = ImagePicker();
    bool isDeletePhoto = false;

    await showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) {

        final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

        return StatefulBuilder(builder: (context, setState) {

          return Stack(
            children: [

              /// BLUR BACKGROUND
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(
                  color: Colors.black.withOpacity(0.25),
                ),
              ),

              /// DIALOG CONTENT
              Center(
                child: Padding(
                  padding: EdgeInsets.only(bottom: keyboardHeight),
                  child: SingleChildScrollView(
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
                          children: [

                            /// TITLE
                            const Text(
                              "Edit Issue",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),

                            const SizedBox(height: 8),

                            /// SUBTITLE (SAMAKAN ADD)
                            const Text(
                              "Update issue detail below",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.black54,
                                fontSize: 14,
                              ),
                            ),

                            const SizedBox(height: 16),

                            /// =====================
                            /// ISSUE INPUT
                            /// =====================
                            SizedBox(
                              height: 100,
                              child: TextField(
                                controller: controller.issues,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                ),
                                maxLines: null,
                                expands: true,
                                decoration: InputDecoration(
                                  hintText: "Issue Description",
                                  filled: true,
                                  fillColor: Colors.grey[100],
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 16,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide.none,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 12),

                            /// =====================
                            /// CATEGORY DROPDOWN
                            /// =====================
                            Obx(() => DropdownButtonFormField<String>(
                              value: controller.selectedCategory.value,
                              items: ["Mayor", "Minor", "Critically"]
                                  .map(
                                    (e) => DropdownMenuItem(
                                      value: e,
                                      child: Text(
                                        e,
                                        style: const TextStyle(
                                          fontFamily: 'Poppins',
                                          fontSize: 14,
                                          color: Colors.black,
                                        ),
                                      ),
                                    ),
                                  )
                                  .toList(),
                              onChanged: (value) {
                                if (value != null) {
                                  controller.selectedCategory.value = value;
                                }
                              },
                              decoration: InputDecoration(
                                hintText: "Select Category",
                                filled: true,
                                fillColor: Colors.grey[100],
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 16,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              dropdownColor: Colors.white,
                              icon: const Icon(
                                Icons.keyboard_arrow_down,
                                color: Colors.grey,
                              ),
                              style: const TextStyle(
                                fontFamily: 'Poppins',
                                fontSize: 16,
                                color: Colors.black,
                              ),
                              isDense: true,
                            )),

                            const SizedBox(height: 12),

                            /// =====================
                            /// PHOTO BUTTON (CAMERA + GALLERY + EDITOR)
                            /// =====================
                            ElevatedButton.icon(
                              onPressed: () {

                                showModalBottomSheet(
                                  context: context,
                                  builder: (context) => SafeArea(
                                    child: Wrap(
                                      children: [

                                        /// CAMERA
                                        ListTile(
                                          leading: const Icon(Icons.camera_alt),
                                          title: const Text('Take a Photo'),
                                          onTap: () async {

                                            final navigator = Navigator.of(
                                              context,
                                              rootNavigator: true,
                                            );

                                            Navigator.pop(context);

                                            final pickedImage = await picker.pickImage(
                                              source: ImageSource.camera,
                                              imageQuality: 90,
                                            );

                                            if (pickedImage == null) return;

                                            controller.image = pickedImage;

                                            final bytesImage =
                                                await File(pickedImage.path).readAsBytes();

                                            final result = await navigator.push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ImageEditor(image: bytesImage),
                                              ),
                                            );

                                            if (result is Uint8List &&
                                                result.isNotEmpty) {
                                              setState(() {
                                                editedImage = result;
                                              });
                                            } else {
                                              setState(() {});
                                            }
                                          },
                                        ),

                                        /// GALLERY
                                        ListTile(
                                          leading: const Icon(Icons.photo),
                                          title: const Text('Choose from Gallery'),
                                          onTap: () async {

                                            final navigator = Navigator.of(
                                              context,
                                              rootNavigator: true,
                                            );

                                            Navigator.pop(context);

                                            final pickedImage = await picker.pickImage(
                                              source: ImageSource.gallery,
                                              imageQuality: 90,
                                            );

                                            if (pickedImage == null) return;

                                            controller.image = pickedImage;

                                            final bytesImage =
                                                await File(pickedImage.path).readAsBytes();

                                            final result = await navigator.push(
                                              MaterialPageRoute(
                                                builder: (_) =>
                                                    ImageEditor(image: bytesImage),
                                              ),
                                            );

                                            if (result is Uint8List &&
                                                result.isNotEmpty) {
                                              setState(() {
                                                editedImage = result;
                                              });
                                            } else {
                                              setState(() {});
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },

                              icon: controller.image != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(
                                        File(controller.image!.path),
                                        width: 30,
                                        height: 30,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : const Icon(Icons.add_a_photo),

                              label: Text(
                                controller.image != null
                                    ? "Change Photo"
                                    : "Add Photo",
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 16,
                                ),
                              ),

                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.grey[200],
                                foregroundColor: Colors.black87,
                                minimumSize: const Size(160, 42),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),

                            /// =====================
                            /// PREVIEW IMAGE
                            /// =====================
                            if (controller.image != null || editedImage != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Center(
                                  child: Stack(
                                    alignment: Alignment.center,
                                    children: [

                                      /// IMAGE
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: SizedBox(
                                          width: 140,
                                          height: 160,
                                          child: editedImage != null
                                              ? Image.memory(
                                                  editedImage!,
                                                  fit: BoxFit.cover,
                                                )
                                              : Image.file(
                                                  File(controller.image!.path),
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      ),

                                      /// 🔥 OVERLAY
                                      Container(
                                        width: 140,
                                        height: 160,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(16),
                                          color: Colors.black.withOpacity(0.35),
                                        ),
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [

                                            /// EDIT
                                            _overlayAction(
                                              icon: Icons.edit,
                                              label: "Edit",
                                              color: const Color(0xFF37BC7D),
                                              onTap: () async {
                                                Uint8List imageBytes;

                                                if (editedImage != null) {
                                                  imageBytes = editedImage!;
                                                } else {
                                                  imageBytes = await File(controller.image!.path).readAsBytes();
                                                }

                                                final navigator = Navigator.of(context);

                                                final result = await navigator.push(
                                                  MaterialPageRoute(
                                                    builder: (_) => ImageEditor(image: imageBytes),
                                                  ),
                                                );

                                                if (result is Uint8List && result.isNotEmpty) {
                                                  setState(() {
                                                    editedImage = result;
                                                    controller.editedImageTemp = result;
                                                  });
                                                }
                                              },
                                            ),

                                            const SizedBox(width: 20),

                                            /// DELETE
                                            _overlayAction(
                                              icon: Icons.delete,
                                              label: "Delete",
                                              color: Colors.red,
                                              onTap: () {
                                                setState(() {
                                                  controller.image = null;
                                                  editedImage = null;
                                                  isDeletePhoto = true;
                                                });
                                              },
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              

                            const SizedBox(height: 20),

                            /// =====================
                            /// BUTTONS UPDATE / CLOSE
                            /// =====================
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [

                                ElevatedButton(
                                  onPressed: () {

                                    // ✅ VALIDASI REQUIRED
                                    if (controller.issues.text.trim().isEmpty) {
                                      Get.snackbar(
                                        "Warning",
                                        "Issue wajib diisi",
                                        backgroundColor: Colors.orange,
                                        colorText: Colors.white,
                                      );
                                      return;
                                    }

                                    // ✅ Kalau lolos validasi baru submit
                                    controller.submitEditImprovement(
                                      context,
                                      imageFile: image,
                                      editedImageBytes: controller.editedImageTemp ?? editedImage,
                                      isDeletePhoto: isDeletePhoto,
                                    );

                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF37BC7D),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    "Update",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.grey[300],
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    "Close",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14,
                                      color: Colors.black87,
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
                ),
              ),
            ],
          );
        });
      },
    );
  }
}



Widget _overlayAction({
  required IconData icon,
  required String label,
  required Color color,
  required VoidCallback onTap,
}) {
  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: color,
            size: 22,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 11,
              fontWeight: FontWeight.w500,
              fontFamily: 'Poppins',
            ),
          ),
        ],
      ),
    ),
  );
}