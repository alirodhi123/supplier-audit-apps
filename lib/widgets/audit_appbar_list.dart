import 'package:flutter/material.dart';

class AuditListHeader extends StatelessWidget {
  /// tinggi maksimum appbar
  final double maxHeight;

  /// tinggi minimum sebelum dianggap collapsed
  final double minHeight;

  const AuditListHeader({
    super.key,
    this.maxHeight = 200,
    this.minHeight = 80,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        // progress scroll (0 = collapsed, 1 = expanded)
        final progress = ((constraints.maxHeight - minHeight) /
                (maxHeight - minHeight))
            .clamp(0.0, 1.0);

        // ukuran font dinamis (ringan, tanpa animasi berat)
        final titleFontSize = 18 + (22 - 18) * progress;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            /// ===== TEXT ATAS (HILANG SAAT SCROLL) =====
            if (progress > 0.35)
              Opacity(
                opacity: progress,
                child: const Text(
                  "Supplier Audit",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),

            /// ===== TITLE =====
            Text(
              "Audit List Supplier",
              style: TextStyle(
                color: Colors.white,
                fontSize: titleFontSize,
                fontWeight: FontWeight.bold,
              ),
            ),

            /// ===== SUBTITLE (OPTIONAL) =====
            if (progress > 0.5)
              Opacity(
                opacity: progress,
                child: const Text(
                  "Monitoring & Evaluation",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
