import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_editor_plus/image_editor_plus.dart';

/// ============================
/// HALAMAN UTAMA UNTUK AMBIL GAMBAR
/// ============================
class CameraEditorPage extends StatefulWidget {
  const CameraEditorPage({super.key});

  @override
  State<CameraEditorPage> createState() => _CameraEditorPageState();
}

class _CameraEditorPageState extends State<CameraEditorPage> {

  final ImagePicker picker = ImagePicker();
  XFile? image;
  Uint8List? editedImage;

  // Future<void> pickAndEditImage() async {

  //   final pickedImage = await picker.pickImage(source: ImageSource.camera);

  //   setState(() {
  //     image = pickedImage;
  //   });
  // }

  Future<void> pickAndEditImage() async {
    final pickedImage = await picker.pickImage(
      source: ImageSource.camera,
      imageQuality: 90,
    );

    if (pickedImage == null) return;

    image = pickedImage;

    // Convert ke bytes
    final bytesImage = await File(pickedImage.path).readAsBytes();

    // Langsung buka editor
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ImageEditor(
          image: bytesImage,
        ),
      ),
    );

    if (result != null && result is Uint8List && result.isNotEmpty) {
      setState(() {
        editedImage = result;
      });
    } else {
      // Kalau cancel editor → tampil original
      setState(() {});
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Camera & Editor Example"),
        actions: [
          image!=null? Padding(padding: EdgeInsets.only(
            right:20
          ),
          child: GestureDetector(
            onTap: () async {
              final bytes = await File(image!.path).readAsBytes();
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  fullscreenDialog: true,
                  builder: (context) => Scaffold(
                    body: SafeArea(
                      child: ImageEditor(
                        image: bytes,
                      ),
                    ),
                  ),
                ),
              );
              if (result == null) {
                print("Image editor return null");
                return;
              }

              if (result is Uint8List && result.isNotEmpty) {
                setState(() {
                  editedImage = result;
                });
              }
            },
            child: Icon(Icons.edit, color: Colors.red,)),
          ): SizedBox()
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Expanded(
              child: Center(
                child: editedImage != null
                    ? Image.memory(
                        editedImage!,
                        fit: BoxFit.cover,
                      )
                    : image != null
                        ? Image.file(
                            File(image!.path),
                            fit: BoxFit.cover,
                          )
                        : const Text(
                            "No Image selected",
                            style: TextStyle(fontSize: 18),
                          ),
              ),
            ),

            ElevatedButton(
              onPressed: pickAndEditImage,
              child: const Text("Take Photo & Edit"),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),

    );
  }
}

