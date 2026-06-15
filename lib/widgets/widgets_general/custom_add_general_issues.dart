import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:supplier_audit_apps/controllers/general_controller.dart';

class GeneralIssuePopup {

  static Future<void> show(BuildContext context) async {

    XFile? image;
    Uint8List? editedImage;
    final ImagePicker picker = ImagePicker();
    final controller = Get.find<GeneralIssueController>();
    controller.keteranganController.clear();

    return await showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (context) {

        final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

        return StatefulBuilder(builder: (context, setState) {
          return Stack(
            children: [

              // BLUR BACKGROUND
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(color: Colors.black.withOpacity(0.25)),
              ),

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

                            // TITLE
                            const Text(
                              "Add General Issue",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // SUBTITLE
                            const Text(
                              "Fill out the details below",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.black54,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 16),

                            // INPUT KETERANGAN
                            SizedBox(
                              height: 100,
                              child: TextField(
                                controller: controller.keteranganController,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                ),
                                maxLines: null,
                                expands: true,
                                decoration: InputDecoration(
                                  hintText: "Keterangan",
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

                            // PHOTO BUTTON
                            ElevatedButton.icon(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  builder: (context) => SafeArea(
                                    child: Wrap(
                                      children: [

                                        // CAMERA
                                        ListTile(
                                          leading: const Icon(Icons.camera_alt),
                                          title: const Text('Take a Photo'),
                                          onTap: () async {
                                            final navigator = Navigator.of(context, rootNavigator: true);
                                            Navigator.pop(context);

                                            final pickedImage = await picker.pickImage(
                                              source: ImageSource.camera,
                                              imageQuality: 90,
                                            );
                                            if (pickedImage == null) return;

                                            image = pickedImage;
                                            controller.imageFile = pickedImage;

                                            final bytesImage = await File(pickedImage.path).readAsBytes();
                                            final result = await navigator.push(
                                              MaterialPageRoute(
                                                builder: (_) => ImageEditor(image: bytesImage),
                                              ),
                                            );

                                            if (result != null && result is Uint8List && result.isNotEmpty) {
                                              setState(() => editedImage = result);
                                            } else {
                                              setState(() {});
                                            }
                                          },
                                        ),

                                        // GALLERY
                                        ListTile(
                                          leading: const Icon(Icons.photo),
                                          title: const Text('Choose from Gallery'),
                                          onTap: () async {
                                            final navigator = Navigator.of(context, rootNavigator: true);
                                            Navigator.pop(context);

                                            final pickedImage = await picker.pickImage(
                                              source: ImageSource.gallery,
                                              imageQuality: 90,
                                            );
                                            if (pickedImage == null) return;

                                            image = pickedImage;
                                            controller.imageFile = pickedImage;

                                            final bytesImage = await File(pickedImage.path).readAsBytes();
                                            final result = await navigator.push(
                                              MaterialPageRoute(
                                                builder: (_) => ImageEditor(image: bytesImage),
                                              ),
                                            );

                                            if (result != null && result is Uint8List && result.isNotEmpty) {
                                              setState(() => editedImage = result);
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
                              icon: image != null
                                  ? ClipRRect(
                                      borderRadius: BorderRadius.circular(8),
                                      child: Image.file(
                                        File(image!.path),
                                        width: 30,
                                        height: 30,
                                        fit: BoxFit.cover,
                                      ),
                                    )
                                  : const Icon(Icons.add_a_photo),
                              label: Text(
                                image != null ? "Change Photo" : "Add Photo",
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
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

                            // PREVIEW IMAGE
                            if (image != null || editedImage != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: SizedBox(
                                  width: 120,
                                  height: 140,
                                  child: editedImage != null
                                      ? Image.memory(editedImage!, fit: BoxFit.cover)
                                      : Image.file(File(image!.path), fit: BoxFit.cover),
                                ),
                              ),

                            const SizedBox(height: 20),

                            // BUTTONS
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [

                                // SAVE
                                ElevatedButton(
                                  onPressed: () async {
                                    if (controller.keteranganController.text.trim().isEmpty) {
                                      Get.snackbar(
                                        "Warning",
                                        "Keterangan wajib diisi",
                                        backgroundColor: Colors.orange,
                                        colorText: Colors.white,
                                      );
                                      return;
                                    }

                                    await controller.submitGeneralIssue(
                                      context,
                                      imageFile: image,
                                      editedImageBytes: editedImage,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF37BC7D),
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text(
                                    "Save",
                                    style: TextStyle(
                                      fontFamily: 'Poppins',
                                      fontSize: 14,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),

                                const SizedBox(width: 12),

                                // CLOSE
                                ElevatedButton(
                                  onPressed: () => Navigator.pop(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.grey[300],
                                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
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