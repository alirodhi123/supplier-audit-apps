import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supplier_audit_apps/controllers/audit_detail_controller.dart';

import 'package:fl_chart/fl_chart.dart';

class DetailInformationPage extends StatelessWidget {
  const DetailInformationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: GetBuilder<AuditDetailController>(
        builder: (controller) {
          return CustomScrollView(
            slivers: [
              const SliverToBoxAdapter(
                child: SizedBox(height: 20),
              ),

              /// ===============================
              /// 🔹 AUDIT DETAIL CARD
              /// ===============================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _AuditDetailSoftCard(controller: controller),
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 15),
              ),

              /// ===============================
              /// 🔹 CARD 2 & 3
              /// ===============================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [

                      /// LEFT CARD
                      Expanded(
                        child: AuditDetailSoftCardLeft(controller: controller),
                      ),

                      const SizedBox(width: 16),

                      /// RIGHT CARD
                      Expanded(
                        child: AuditDetailSoftCardRight(controller: controller),
                      ),

                    ],
                  ),
                ),
              ),

              // ===================
              // CARD DIAGRAM
              // ===================
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: AuditGenderChartCard(controller: controller),
                ),
              ),



              /// ===============================
              /// 🔹 NEXT SECTION (READY)
              /// ===============================
              

              const SliverToBoxAdapter(
                child: SizedBox(height: 40),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// =======================================================
/// 🔹 CARD 1 VENDOR ALAMAT
/// =======================================================
class _AuditDetailSoftCard extends StatelessWidget {
  final AuditDetailController controller;

  const _AuditDetailSoftCard({
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        /// ===============================
        /// 🔹 MAIN CARD
        /// ===============================
        Container(
          margin: const EdgeInsets.only(top: 18),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 12),

              /// 🔹 VENDOR
              Text(
                "${controller.vendorNo.text.trim().isEmpty ? "-" : controller.vendorNo.text} – ${controller.vendorName.text.trim().isEmpty ? "-" : controller.vendorName.text}",
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2E7D32),
                  fontFamily: 'Poppins',
                ),
              ),

              const SizedBox(height: 12),

              /// 🔹 ALAMAT
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.7,
                child: Text(
                  controller.alamat.text.trim().isEmpty ? "-" : controller.alamat.text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Color.fromARGB(180, 0, 0, 0),
                    fontFamily: 'Poppins',
                  ),
                ),
              ),


              const SizedBox(height: 24),

              Divider(
                color: Colors.green.shade50,
                thickness: 0.8,
              ),

              const SizedBox(height: 14),

              /// 🔹 DATE
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _CircleIcon(
                    icon: Icons.calendar_month,
                    color: Colors.green.shade200,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    controller.tglAudit.text.trim().isEmpty ? "-" : controller.tglAudit.text,
                    style: TextStyle(
                      fontSize: 16,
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

        /// ===============================
        /// 🔹 FLOATING STATUS BADGE
        /// ===============================
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Center(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.95),
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.35),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Text(
                "Audit Day",
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 1,
                ),
              ),
            ),
          ),
        ),



      ],
    );
  }
}

/// ===============================
/// 🔹 ICON CIRCLE
/// ===============================
class _CircleIcon extends StatelessWidget {
  final IconData icon;
  final Color color;

  const _CircleIcon({
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color,
      ),
      child: Icon(
        icon,
        size: 16,
        color: Colors.white,
      ),
    );
  }
}

// =======================
// FOR CARD 2 PENANGGUNG JAWAB NOMOR TELPON
// =======================
class AuditDetailSoftCardLeft extends StatelessWidget {
  final AuditDetailController controller;

  const AuditDetailSoftCardLeft({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.5,
        margin: const EdgeInsets.only(top: 18),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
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
          crossAxisAlignment: CrossAxisAlignment.center, // ⭐ CENTER COLUMN
          children: [

            /// PENANGGUNG JAWAB
            const Text(
              "Penanggung Jawab",
              textAlign: TextAlign.center, // ⭐ CENTER TEXT
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color.fromARGB(153, 44, 44, 44),
                fontFamily: 'Poppins',
              ),
            ),

            const SizedBox(height: 6),

            Text(
              controller.penanggungJawab.text.trim().isEmpty ? "-" : controller.penanggungJawab.text,
              textAlign: TextAlign.center, // ⭐ CENTER TEXT
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
                fontFamily: 'Poppins',
              ),
            ),

            const SizedBox(height: 20),

            /// EMAIL
            const Text(
              "Email",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color.fromARGB(153, 44, 44, 44),
                fontFamily: 'Poppins',
              ),
            ),

            const SizedBox(height: 6),

            Text(
              controller.email.text.trim().isEmpty ? "-" : controller.email.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );

  }
}

// ==================================
// FOR CARD 3 PRODUK JASA & NO TELPON
// ==================================
class AuditDetailSoftCardRight extends StatelessWidget {
  final AuditDetailController controller;

  const AuditDetailSoftCardRight({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 18),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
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
          crossAxisAlignment: CrossAxisAlignment.center, // ⭐ CENTER COLUMN
          children: [

            /// PENANGGUNG JAWAB
            const Text(
              "Barang / Jasa",
              textAlign: TextAlign.center, // ⭐ CENTER TEXT
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color.fromARGB(153, 44, 44, 44),
                fontFamily: 'Poppins',
              ),
            ),

            const SizedBox(height: 6),

            Text(
              controller.produkJasa.text.trim().isEmpty ? "-" : controller.produkJasa.text,
              textAlign: TextAlign.center, // ⭐ CENTER TEXT
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
                fontFamily: 'Poppins',
              ),
            ),

            const SizedBox(height: 20),

            /// TELP
            const Text(
              "Telp.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color.fromARGB(153, 44, 44, 44),
                fontFamily: 'Poppins',
              ),
            ),

            const SizedBox(height: 6),

            Text(
              controller.telepon.text.trim().isEmpty ? "-" : controller.telepon.text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF2E7D32),
                fontFamily: 'Poppins',
              ),
            ),
          ],
        ),
      ),
    );

  }
}

// =======================
// CARD DIAGRAM
// =======================

class AuditGenderChartCard extends StatelessWidget {
  final AuditDetailController controller;

  const AuditGenderChartCard({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final int laki = int.tryParse(controller.laki.text) ?? 0;
    final int perempuan = int.tryParse(controller.perempuan.text) ?? 0;
    final int total = int.tryParse(controller.totalKaryawan.text) ?? 0;

    return Container(
      margin: const EdgeInsets.only(top: 18),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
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
        children: [

          /// TITLE
          const Text(
            "Persentase Karyawan",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2E7D32),
              fontFamily: 'Poppins',
            ),
          ),

          const SizedBox(height: 24),

          /// PIE CHART
          SizedBox(
            height: 220,
            child: PieChart(
              PieChartData(
                sectionsSpace: 3,
                centerSpaceRadius: 40,
                sections: [
                  PieChartSectionData(
                    value: laki.toDouble(),
                    title: total == 0
                        ? "0%"
                        : "${((laki / total) * 100).toStringAsFixed(0)}%",
                    radius: 60,
                    color: Color(0xFF27AE60),
                    titleStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  PieChartSectionData(
                    value: perempuan.toDouble(),
                    title: total == 0
                        ? "0%"
                        : "${((perempuan / total) * 100).toStringAsFixed(0)}%",
                    radius: 60,
                    color: Colors.orange.withOpacity(0.95),
                    titleStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          /// LEGEND
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _LegendItem(color: Color(0xFF27AE60), text: "Laki-laki ($laki)"),
              const SizedBox(width: 20),
              _LegendItem(color: Colors.orange.withOpacity(0.95), text: "Perempuan ($perempuan)"),
            ],
          ),

          const SizedBox(height: 10),

          /// ===== TOTAL =====
          Text(
            "Total Karyawan : $total",
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

// ================
// LEGEND
// ================
class _LegendItem extends StatelessWidget {
  final Color color;
  final String text;

  const _LegendItem({
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            fontFamily: 'Poppins',
          ),
        ),
      ],
    );
  }
}



