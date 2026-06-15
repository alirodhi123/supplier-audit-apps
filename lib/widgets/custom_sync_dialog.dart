import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import 'package:supplier_audit_apps/widgets/custom_sync_animation.dart';


// =============================
// SYNC DIALOG KUCING
// =============================
class SyncDialog {
  static bool _isDialogOpen = false;

  /// === SHOW DIALOG ===
  static void showSyncDialog() {
    if (_isDialogOpen) return;
    _isDialogOpen = true;

    Get.dialog(
      barrierColor: Colors.black.withOpacity(0.45),
      barrierDismissible: false,
      Center(
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.85, end: 1),
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeOutCubic,
          builder: (context, value, child) {
            return Opacity(
              opacity: value,
              child: Transform.scale(
                scale: value,
                child: child,
              ),
            );
          },
          child: _dialogContent(),
        ),
      ),
    ).then((_) => _isDialogOpen = false);
  }

  /// === CLOSE DIALOG ===
  static void closeSyncDialog() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
    _isDialogOpen = false;
  }

  /// === UI ===
  static Widget _dialogContent() {
    return Container(
      width: 300,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 32,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// === ORANGE AREA (KUCING) ===
          Container(
            height: 180, // ⬅️ KUNCI DI SINI
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFFFD180), // orange soft
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: Center(
              child: Lottie.asset(
                "assets/animation/cat_animation.json",
                width: 220,
                height: 220,
                repeat: true,
                frameRate: FrameRate(90),
              ),
            ),
          ),

          /// === WHITE AREA (TEXT) ===
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(24, 18, 24, 24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(24),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  "Mengambil data audit",
                  style: TextStyle(
                    fontFamily: 'Poppins',
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.none,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    
                    SizedBox(width: 4),
                    AnimatedDots(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

}

// ========== WIDGET POP UP SYNC SUCCESS ================
class SyncSuccessDialog {
  static void show({VoidCallback? onOk}) {
    Get.dialog(
      barrierColor: Colors.black.withOpacity(0.35),
      barrierDismissible: false,
      Center(
        child: Container(
          width: 300,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 30,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              /// ===============================
              /// GREEN / TOP CONTAINER
              /// ===============================
              Container(
                height: 150, // ⬅️ lebih pendek & proporsional
                width: double.infinity,
                decoration: const BoxDecoration(
                  color: Color.fromARGB(255, 112, 223, 162),
                  borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Center(
                  child: Lottie.asset(
                    "assets/animation/sync_success.json",
                    width: 160,
                    height: 160,
                    repeat: true,
                    frameRate: FrameRate(60),
                  ),
                ),
              ),

              /// ===============================
              /// WHITE / BOTTOM CONTAINER
              /// ===============================
              Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(28),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      "Success",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        fontFamily: "Poppins",
                        color: Color.fromARGB(180, 31, 30, 30),
                        decoration: TextDecoration.none,
                      ),
                    ),

                    const SizedBox(height: 6),

                    const Text(
                      "Data berhasil disinkronkan",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 14,
                        fontFamily: "Poppins",
                        color: Color.fromARGB(140, 31, 30, 30),
                        decoration: TextDecoration.none,
                      ),
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2D9966),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          Get.back();
                          onOk?.call();
                        },
                        child: const Text(
                          "Oke",
                          style: TextStyle(
                            fontFamily: "Poppins",
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}




// ========== WIDGET POP UP SYNC GAGAL ================

class SyncFailedDialog {
  static void show({
    String message = "Sinkronisasi gagal.",
    VoidCallback? onOk,
  }) {
    Get.dialog(
      barrierDismissible: false,
      Center(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: Container(
            width: 300,
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.08),
                  blurRadius: 30,
                  offset: const Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                /// === RED AREA (ATAS) ===
                Container(
                  height: 150,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color.fromARGB(255, 223, 112, 121),
                  ),
                  child: Center(
                    child: Lottie.asset(
                      "assets/animation/sync_error.json",
                      width: 180,
                      height: 180,
                      repeat: true,
                      frameRate: FrameRate(60),
                    ),
                  ),
                ),

                /// === WHITE AREA (BAWAH) ===
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
                  child: Column(
                    children: [
                      const Text(
                        "Failed",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          fontFamily: "Poppins",
                          color: Color.fromARGB(137, 31, 30, 30),
                          decoration: TextDecoration.none,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 14,
                          fontFamily: "Poppins",
                          color: Color.fromARGB(137, 31, 30, 30),
                          decoration: TextDecoration.none,
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                          ),
                          onPressed: () {
                            Get.back();
                            onOk?.call();
                          },
                          child: const Text(
                            "Oke",
                            style: TextStyle(
                              fontFamily: "Poppins",
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              decoration: TextDecoration.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}