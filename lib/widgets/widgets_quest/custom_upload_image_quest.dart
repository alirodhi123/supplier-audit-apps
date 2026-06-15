import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supplier_audit_apps/controllers/questionnaire_controller.dart';
import 'package:supplier_audit_apps/models/questionnaire_model.dart';


class AddImageQuestPopup {
  /// Terima questToEdit sebagai parameter
  static Future<String?> show(
    BuildContext context, {
    required Questionnaire questToEdit,
  }) async {

    final controller = Get.put(QuestionnaireController());
    controller.editingQuest = questToEdit;

    controller.images.clear();
    controller.editedImagesTemp.clear();

    XFile? image;
    final picker = ImagePicker();
    bool isDeletePhoto = false;

    Uint8List? editedImage = controller.editedImageTemp;
    String? existingPhoto = questToEdit.photoPath;

    List<XFile> images = [];
    List<Uint8List> editedImages = [];

    if (existingPhoto != null && existingPhoto.isNotEmpty) {
      image = XFile(existingPhoto);
    }

    final ketEvidenceController = TextEditingController(
      text: questToEdit.ketEvidence ?? "",
    );

    // ✅ SESUDAH — load bytes dari file yang sudah ada
    if (questToEdit.photoPaths != null && questToEdit.photoPaths!.isNotEmpty) {
      for (final path in questToEdit.photoPaths!) {
        final file = File(path);
        if (await file.exists()) {
          images.add(XFile(path));
          final bytes = await file.readAsBytes(); // load bytes asli dari file
          editedImages.add(bytes);
        }
      }
    }

    return await showDialog<String>(
      context: context,
      barrierDismissible: true,
      builder: (context) {
        final keyboardHeight = MediaQuery.of(context).viewInsets.bottom;

        return StatefulBuilder(builder: (context, setState) {
          return Stack(
            children: [
              // Blur background
              BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                child: Container(color: Colors.black.withOpacity(0.25)),
              ),
              // Dialog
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
                            const Text(
                              "Upload Evidence Photo",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              "Choose or take a photo to attach",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                color: Colors.black54,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 16),

                            SizedBox(
                              height: 100,
                              child: TextField(
                                controller: ketEvidenceController,
                                style: const TextStyle(
                                  fontFamily: 'Poppins',
                                  fontSize: 14,
                                ),
                                maxLines: null,
                                expands: true,
                                decoration: InputDecoration(
                                  hintText: "Keterangan Evidence",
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

                            const SizedBox(height: 16),

                            // Button Add Photo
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
                                            final navigator = Navigator.of(context, rootNavigator: true);
                                            Navigator.pop(context);

                                            final pickedImage = await picker.pickImage(
                                              source: ImageSource.camera,
                                              imageQuality: 90,
                                            );

                                            if (pickedImage == null) return;

                                            final bytesImage = await File(pickedImage.path).readAsBytes();

                                            final result = await navigator.push(
                                              MaterialPageRoute(
                                                builder: (_) => ImageEditor(image: bytesImage),
                                              ),
                                            );

                                            if (result is Uint8List && result.isNotEmpty) {
                                              // setState(() { editedImage = result; });

                                              // for multiple image
                                              setState(() {
                                                images.add(pickedImage);

                                                if (result is Uint8List && result.isNotEmpty) {
                                                  editedImages.add(result);
                                                } else {
                                                  editedImages.add(Uint8List(0)); // tetap slot, tapi jelas
                                                }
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
                                            final navigator = Navigator.of(context, rootNavigator: true);
                                            Navigator.pop(context);

                                            final pickedImage = await picker.pickImage(
                                              source: ImageSource.gallery,
                                              imageQuality: 90,
                                            );

                                            if (pickedImage == null) return;

                                            final bytesImage = await File(pickedImage.path).readAsBytes();

                                            final result = await navigator.push(
                                              MaterialPageRoute(
                                                builder: (_) => ImageEditor(image: bytesImage),
                                              ),
                                            );

                                            if (result is Uint8List && result.isNotEmpty) {
                                              // setState(() { editedImage = result; });

                                              // for multiple image
                                              setState(() {
                                                images.add(pickedImage);

                                                if (result is Uint8List && result.isNotEmpty) {
                                                  editedImages.add(result);
                                                } else {
                                                  editedImages.add(Uint8List(0)); // tetap slot, tapi jelas
                                                }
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
                              icon: images.isNotEmpty
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(
                                    File(images.last.path),
                                    width: 30,
                                    height: 30,
                                    fit: BoxFit.cover,
                                  ),
                                )
                              : const Icon(Icons.add_a_photo),
                              label: Text(
                              "Add Photo",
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

                            // Preview photo
                            if (images.isNotEmpty || editedImages.isNotEmpty)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: List.generate(images.length, (index) {
                                    return Stack(
                                      children: [
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(12),
                                          child: SizedBox(
                                            width: 100,
                                            height: 120,
                                            // ✅ SESUDAH — cek apakah bytes valid sebelum pakai Image.memory
                                            child: (editedImages.length > index && editedImages[index].isNotEmpty)
                                                ? Image.memory(editedImages[index], fit: BoxFit.cover)
                                                : Image.file(File(images[index].path), fit: BoxFit.cover),
                                          ),
                                        ),

                                        Positioned.fill(
                                          child: Container(
                                            decoration: BoxDecoration(
                                              borderRadius: BorderRadius.circular(12),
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
                                                    Uint8List bytes;

                                                    // ✅ SESUDAH — tambah cek isNotEmpty
                                                    if (editedImages.length > index && editedImages[index].isNotEmpty) {
                                                      bytes = editedImages[index];
                                                    } else {
                                                      bytes = await File(images[index].path).readAsBytes();
                                                    }

                                                    final navigator = Navigator.of(context, rootNavigator: true);

                                                    final result = await navigator.push(
                                                      MaterialPageRoute(
                                                        builder: (_) => ImageEditor(image: bytes),
                                                      ),
                                                    );

                                                    if (result is Uint8List && result.isNotEmpty) {
                                                      setState(() {
                                                        if (index < editedImages.length) {
                                                          editedImages[index] = result;
                                                        } else {
                                                          editedImages.add(result);
                                                        }
                                                      });
                                                    }
                                                  }
                                                ),

                                                const SizedBox(width: 16),

                                                /// DELETE
                                                _overlayAction(
                                                  icon: Icons.delete,
                                                  label: "Delete",
                                                  color: Colors.red,
                                                  onTap: () {
                                                    setState(() {
                                                      images.removeAt(index);

                                                      if (index < editedImages.length) {
                                                        editedImages.removeAt(index);
                                                      }

                                                      /// 🔥 kalau sudah tidak ada gambar → tandai delete
                                                      if (images.isEmpty) {
                                                        isDeletePhoto = true;
                                                        images.clear();
                                                        editedImages.clear();
                                                        controller.images.clear();
                                                        controller.editedImagesTemp.clear();
                                                      } else {
                                                        isDeletePhoto = false;
                                                      }
                                                    });
                                                  },
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    );
                                  }),
                                )
                              ),

                            const SizedBox(height: 20),

                            // Save / Close buttons
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ElevatedButton(
                                  onPressed: () async {
                                    // Upload via controller
                                    controller.images = List<XFile>.from(images);
                                    controller.editedImagesTemp = List<Uint8List>.from(editedImages);
                                    controller.ketEvidence = ketEvidenceController.text;


                                    print("🔥 INPUT TEXT: ${ketEvidenceController.text}");

                                    await controller.uploadQuestImage(
                                      imageFile: null,
                                      editedImageBytes: null,
                                      isDeletePhoto: isDeletePhoto,
                                      ketEvidence: ketEvidenceController.text,
                                    );

                                    // Ambil path baru
                                    String? newPhotoPath;

                                    if (images.isNotEmpty) {
                                      newPhotoPath = images.first.path;
                                    } else {
                                      newPhotoPath = null;
                                    }

                                    // 🔥 Tutup dialog + kirim hasil
                                    // Navigator.of(Get.context!).pop(newPhotoPath);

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