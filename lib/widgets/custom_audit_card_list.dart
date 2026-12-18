import 'package:flutter/material.dart';
import 'package:supplier_audit_apps/utils/audit_state_helper.dart';

class AuditCard extends StatelessWidget {
  final String title;
  final String date;
  final String state;
  final String vendorNo;
  final String vendorName;
  final String auditor;
  final int totalIssues;

  /// Tambahkan callback ketika card di tap
  final VoidCallback? onTap;

  const AuditCard({
    super.key,
    required this.title,
    required this.date,
    required this.state,
    this.onTap,
    required this.vendorNo, 
    required this.vendorName, 
    required this.auditor,
    required this.totalIssues,

    
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul + Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2E7D32),
                      fontFamily: 'Poppins'
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: AuditStateHelper.color(state).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(50),
                  ),
                  
                  // WIDGET STATUS
                  child: Text(
                    AuditStateHelper.label(state),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: AuditStateHelper.color(state),
                    ),
                  ),
                ),
              ],
            ),

            // ========== NAMA VENDOR =========
            Text(
              '$vendorNo - $vendorName',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: Color.fromARGB(176, 0, 0, 0),
                fontFamily: 'Poppins'
              ),
            ),

            const SizedBox(height: 3),

            /// ===============================
            /// 🔹 AUDITOR SECTION
            /// ===============================
            Row(
              crossAxisAlignment: CrossAxisAlignment.center, // 🔹 icon & teks vertikal center
              children: [
                /// ICON
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.blue.shade200,
                  ),
                  child: const Icon(
                    Icons.verified_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(width: 8),

                /// LABEL + AUDITOR NAMES (satu string)
                Expanded(
                  child: Text(
                    "Auditor: ${auditor.isEmpty ? '-' : auditor}",
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      fontFamily: 'Poppins',
                    ),
                    overflow: TextOverflow.ellipsis, // jika terlalu panjang
                  ),
                ),
              ],
            ),


            
            const SizedBox(height: 12),
            // Divider full-width, tipis, soft
            Divider(
              color: Colors.green.shade50,
              thickness: 0.8,
            ),
            const SizedBox(height: 2),
            // Row: Icon Tanggal + Tanggal + Icon Temuan + Temuan
            Row(
              children: [
                // Icon Tanggal
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.green.shade200,
                  ),
                  child: const Icon(Icons.calendar_month, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 6),
                // Tanggal
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color.fromARGB(176, 0, 0, 0),
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(width: 12),

                // Icon Temuan
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.red.shade200, // merah soft
                  ),
                  child: const Icon(Icons.report, size: 16, color: Colors.white),
                ),
                const SizedBox(width: 6),
                // Total Temuan
                Text(
                  '$totalIssues Temuan',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: Color.fromARGB(176, 0, 0, 0),
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }









}
