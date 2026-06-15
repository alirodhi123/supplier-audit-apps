import 'package:flutter/material.dart';

class UploadOdooButton extends StatelessWidget {
  final VoidCallback? onTap;
  final String label; // ⬅️ tambahin ini

  const UploadOdooButton({
    super.key,
    this.onTap,
    required this.label, // ⬅️ wajib diisi
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_upload_rounded,
              size: 18,
              color: Color(0xFF2D9966),
            ),
            const SizedBox(width: 6),
            Text(
              label, // ⬅️ pakai variable
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: Color(0xFF2D9966),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );
  }
}