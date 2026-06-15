import 'package:flutter/material.dart';
import 'package:get/get.dart';

class CustomAlert {
  // 🔴 Alert Error (Merah)
  static void error({
    required String message,
    String title = "Peringatan",
  }) {
    _showDialog(
      icon: Icons.error_outline,
      iconColor: const Color.fromARGB(255, 196, 71, 71),
      title: title,
      message: message,
      buttonColor: const Color.fromARGB(255, 196, 71, 71),
    );
  }

  // 🟡 Alert Warning (Kuning)
  static void warning({
    required String message,
    String title = "Perhatian",
  }) {
    _showDialog(
      icon: Icons.warning_amber_rounded,
      iconColor: Colors.orange,
      title: title,
      message: message,
      buttonColor: Colors.orange,
    );
  }

  // 🟢 Alert Success (Hijau)
  static void success({
    required String message,
    String title = "Berhasil",
  }) {
    _showDialog(
      icon: Icons.check_circle_outline,
      iconColor: Colors.green,
      title: title,
      message: message,
      buttonColor: Colors.green,
    );
  }

  // 🛠️ Core dialog GetX
  static void _showDialog({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String message,
    required Color buttonColor,
  }) {
    Get.generalDialog(
      barrierDismissible: true,
      barrierLabel: "CustomAlert",
      transitionDuration: const Duration(milliseconds: 250),
      pageBuilder: (context, animation, secondaryAnimation) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: Container(
              width: 280,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 50, color: iconColor),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: buttonColor,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => Get.back(),
                      child: const Text(
                        "Tutup",
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  )
                ],
              ),
            ),
          ),
        );
      },
      transitionBuilder: (context, animation, secondaryAnimation, child) {
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.9, end: 1.0).animate(animation),
            child: child,
          ),
        );
      },
    );
  }
}
