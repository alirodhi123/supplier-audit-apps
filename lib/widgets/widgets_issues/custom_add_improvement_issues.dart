import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_editor_plus/image_editor_plus.dart';
import 'package:sqflite/sqflite.dart';
import 'package:supplier_audit_apps/controllers/improvement_controller.dart';
import 'package:supplier_audit_apps/models/improvement_model.dart';
import 'package:supplier_audit_apps/services/db_helper.dart';

class IssuePopup {

  static Future<ImprovementModel?> show(BuildContext context) async {

    final TextEditingController issueController = TextEditingController();
    String selectedCategory = "Minor";
    XFile? image;
    Uint8List? editedImage;
    final ImagePicker picker = ImagePicker();


    final controller = Get.put(ImprovementIssuesController());
    controller.resetForm();

    return await showDialog<ImprovementModel>(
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
                child: Container(
                  color: Colors.black.withOpacity(0.25),
                ),
              ),
              // Geser dialog ke atas saat keyboard muncul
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
                            
                            // Title
                            const Text(
                              "Add New Issue",
                              style: TextStyle(
                                fontFamily: 'Poppins',
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Subtitle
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

                            // =====================
                            // Input Issue
                            // =====================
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

                            // =====================
                            // Category Dropdown
                            // =====================
                            Obx(() => DropdownButtonFormField<String>(
                              value: controller.selectedCategory.value,
                              items: ["Minor", "Mayor", "Critically"]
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
                                fontSize: 14,
                                color: Colors.black,
                              ),
                              isDense: true,
                            )),


                            const SizedBox(height: 12),

                            // =====================
                            // Photo Button (Camera + Gallery)
                            // =====================
                            ElevatedButton.icon(
                              onPressed: () {
                                showModalBottomSheet(
                                  context: context,
                                  builder: (context) => SafeArea(
                                    child: Wrap(
                                      children: [

                                        // =======================
                                        // CAMERA
                                        // =======================
                                        ListTile(
                                          leading: const Icon(Icons.camera_alt),
                                          title: const Text('Take a Photo'),
                                          onTap: () async {
                                            final navigator = Navigator.of(context, rootNavigator: true); // ⭐ SIMPAN CONTEXT

                                            Navigator.pop(context);
                                            final pickedImage = await picker.pickImage(
                                              source: ImageSource.camera,
                                              imageQuality: 90,
                                            );
                                            print("STEP 1 pickedImage: $pickedImage");
                                            print("STEP 2 path: ${pickedImage?.path}");
                                            
                                            if (pickedImage == null) return;

                                            image = pickedImage;
                                            // INSERT IMAGE DI CONTROLLER
                                            controller.image = pickedImage;

                                            // Convert ke bytes
                                            final bytesImage = await File(pickedImage.path).readAsBytes();
                                            print("STEP 3 bytes length: ${bytesImage.length}");

                                            print("STEP 4 before editor open");
                                            
                                            // Langsung buka editor
                                             final result = await navigator.push(
                                              MaterialPageRoute(
                                                builder: (_) => ImageEditor(image: bytesImage),
                                              ),
                                            );

                                            print("STEP 4 after editor close");
                                            print("STEP 4 type: ${result.runtimeType}");

                                            
                                            if (result is Uint8List) {
                                              print("STEP 5 edited bytes length: ${result.length}");
                                            }

                                            if (result != null && result is Uint8List && result.isNotEmpty) {
                                              
                                              print("STEP 6 SET edited image");
                                              setState(() {
                                                editedImage = result;
                                              });
                                            } else {
                                              // Kalau cancel editor → tampil original
                                              setState(() {});
                                            }
                                          },
                                        ),

                                        // =======================
                                        // GALLERY
                                        // =======================
                                        ListTile(
                                          leading: const Icon(Icons.photo),
                                          title: const Text('Choose from Gallery'),
                                          onTap: () async {
                                            final navigator = Navigator.of(context, rootNavigator: true); // ⭐ SIMPAN CONTEXT

                                            Navigator.pop(context);
                                            final pickedImage = await picker.pickImage(
                                              source: ImageSource.gallery,
                                              imageQuality: 90,
                                            );
                                            print("STEP 1 pickedImage: $pickedImage");
                                            print("STEP 2 path: ${pickedImage?.path}");
                                            
                                            if (pickedImage == null) return;

                                            image = pickedImage;
                                            // INSERT IMAGE DI CONTROLLER
                                            controller.image = pickedImage;

                                            // Convert ke bytes
                                            final bytesImage = await File(pickedImage.path).readAsBytes();
                                            print("STEP 3 bytes length: ${bytesImage.length}");

                                            print("STEP 4 before editor open");
                                            
                                            // Langsung buka editor
                                             final result = await navigator.push(
                                              MaterialPageRoute(
                                                builder: (_) => ImageEditor(image: bytesImage),
                                              ),
                                            );

                                            print("STEP 4 after editor close");
                                            print("STEP 4 type: ${result.runtimeType}");

                                            
                                            if (result is Uint8List) {
                                              print("STEP 5 edited bytes length: ${result.length}");
                                            }

                                            if (result != null && result is Uint8List && result.isNotEmpty) {
                                              
                                              print("STEP 6 SET edited image");
                                              setState(() {
                                                editedImage = result;
                                              });
                                            } else {
                                              // Kalau cancel editor → tampil original
                                              setState(() {});
                                            }

                                          },
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },

                              // ==================================
                              // CHANGE PHOTO
                              // ==================================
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
                            
                            // =====================
                            // Preview Image (lebih besar)
                            // =====================
                            if (image != null || editedImage != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: SizedBox(
                                  width: 120,
                                  height: 140,
                                  child: editedImage != null
                                      ? Image.memory(
                                          editedImage!,
                                          fit: BoxFit.cover,
                                        )
                                      : Image.file(
                                          File(image!.path),
                                          fit: BoxFit.cover,
                                        ),
                                ),
                              ),


                            const SizedBox(height: 20),

                            // =====================
                            // Buttons Save / Close
                            // =====================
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
                                    controller.submitImprovement(
                                      context,
                                      imageFile: image,
                                      editedImageBytes: editedImage,
                                    );

                                  },

                                  // 4️⃣ Close dialog / pop 
                                  //Navigator.pop(context, data);                                 

                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF37BC7D),
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 24, vertical: 12),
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
                                  onPressed: () {
                                    Navigator.pop(context);
                                  },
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

