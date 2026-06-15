import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supplier_audit_apps/controllers/dashboard_controller.dart';
import 'package:supplier_audit_apps/controllers/session_controller.dart';
import 'package:supplier_audit_apps/services/route_service.dart';
import 'package:supplier_audit_apps/widgets/custom_audit_card_list.dart';
import 'package:supplier_audit_apps/widgets/custom_logout.dart';

class DashboardAuditPage extends GetView<DashboardController> {
  const DashboardAuditPage({super.key});

  @override
  Widget build(BuildContext context) {
    final session = Get.find<SessionController>();
    final controller = Get.find<DashboardController>();

    return GestureDetector(
      onTap: () {
        // Hilangkan fokus keyboard saat tap di luar TextField
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        body: Stack(
          children: [
            // ===== Background Hijau =====
            Container(
              width: double.infinity,
              height: MediaQuery.of(context).size.height * 0.99,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  colors: [
                    Color(0xFF2D9966),
                    Color(0xFF37BC7D),
                    Color(0xFF31D492),
                  ],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(20, 40, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ===== TITLE + STATUS + LOGOUT =====
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Audit List",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                        ),
                      ),
                      Row(
                        children: [
                          Obx(() {
                            final online = controller.isOnline.value;
                            final statusColor = online ? const Color(0xFF2D9966) : Colors.redAccent;

                            return Container(
                              height: 36,
                              padding: const EdgeInsets.symmetric(horizontal: 14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: const [
                                  BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, 2)),
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.circle, color: statusColor, size: 10),
                                  const SizedBox(width: 6),
                                  Text(
                                    online ? "Online" : "Offline",
                                    style: TextStyle(
                                      color: statusColor,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w400,
                                      fontFamily: 'Poppins',
                                    ),
                                  ),
                                ],
                              ),
                            );
                          }),
                          const SizedBox(width: 12),
                          const LogoutButton(),
                        ],
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  // ===== Greeting =====
                  Text(
                    "Hi, ${controller.model.value.username}",
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.w400,
                      fontFamily: 'Poppins',
                    ),
                  ),

                  const SizedBox(height: 18),

                  // ===== SEARCH BAR + BUTTON + SYNC =====
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: TextField(
                            controller: controller.searchController,
                            focusNode: controller.searchFocusNode,
                            onChanged: controller.onSearchChanged,
                            autofocus: false, // keyboard tidak muncul otomatis
                            style: const TextStyle(color: Colors.white, height: 1.2),
                            decoration: InputDecoration(
                              hintText: "Search audit supplier...",
                              hintStyle: const TextStyle(color: Colors.white70),
                              prefixIcon: const Icon(Icons.search, color: Colors.white),
                              suffixIcon: Obx(() {
                                return controller.searchText.value.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.close, color: Colors.white),
                                        onPressed: controller.onClearSearch,
                                      )
                                    : const SizedBox.shrink();
                              }),
                              border: InputBorder.none,
                              contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 46,
                        child: ElevatedButton(
                          onPressed: controller.onSearchSubmit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: const Color(0xFF2D9966),
                            elevation: 0,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          ),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(horizontal: 16),
                            child: Text(
                              "Cari",
                              style: TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Poppins'),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const SyncButton(),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ===== FILTER STATUS =====
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        statusFilterButton(label: "Draft", status: AuditStatus.draft, controller: controller),
                        const SizedBox(width: 8),
                        statusFilterButton(label: "Prepared", status: AuditStatus.prepared, controller: controller),
                        const SizedBox(width: 8),
                        statusFilterButton(label: "Audit Day", status: AuditStatus.auditDay, controller: controller),
                        const SizedBox(width: 8),
                        statusFilterButton(label: "Audit Result", status: AuditStatus.auditResult, controller: controller),
                        const SizedBox(width: 8),
                        statusFilterButton(label: "Finish", status: AuditStatus.finish, controller: controller),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // ===== Container Putih Scrollable =====
            Positioned(
              top: 250,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(60), topRight: Radius.circular(60)),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                  child: Obx(() {
                    if (controller.isLoading.value) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    if (controller.fetchAudit.isEmpty) {
                      return const Center(
                        child: Text("Belum ada data audit", style: TextStyle(color: Colors.black54)),
                      );
                    }

                    return CustomScrollView(
                      slivers: [
                        const SliverToBoxAdapter(child: SizedBox(height: 20)),
                        SliverList(
                          delegate: SliverChildBuilderDelegate(
                            (context, index) {
                              final item = controller.fetchAudit[index];

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 12),
                                child: AuditCard(
                                  title: item.name,
                                  date: item.tglAudit,
                                  state: item.status,
                                  vendorNo: item.vendorNo,
                                  vendorName: item.vendorName,
                                  auditor: item.auditor,
                                  totalIssues: item.totalIssues ?? 0,
                                  onTap: () async {
                                    await controller.setActiveAudit(item.id ?? 0);
                                    Get.toNamed(RouteService.auditDetail, arguments: item);
                                  },
                                ),
                              );
                            },
                            childCount: controller.fetchAudit.length,
                          ),
                        ),
                      ],
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================= SYNC BUTTON WIDGET =================
class SyncButton extends GetView<DashboardController> {
  const SyncButton({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final syncing = controller.isSyncing.value;

      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: syncing ? null : controller.syncData,
        child: Container(
          height: 44,
          width: 44,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.18),
            borderRadius: BorderRadius.circular(14),
          ),
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: syncing ? 1 : 0),
            duration: const Duration(milliseconds: 800),
            curve: Curves.linear,
            onEnd: () {
              if (syncing) {
                // loop manual
                controller.isSyncing.value = true;
              }
            },
            builder: (context, value, child) {
              return Transform.rotate(
                angle: value * 6.283185, // 2π
                child: child,
              );
            },
            child: const Icon(
              Icons.sync,
              color: Colors.white,
              size: 20,
            ),
          ),
        ),
      );
    });
  }
}



// ================= FILTER BUTTON ==============
Widget statusFilterButton({
  required String label,
  required AuditStatus status,
  required DashboardController controller,
}) {
  return Obx(() {
    final bool isActive = controller.selectedStatus.value == status;

    return GestureDetector(
      onTap: () => controller.setStatus(status),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive
              ? Colors.white
              : Colors.white.withOpacity(0.22), // 🔥 sama persis logout
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isActive
                ? const Color(0xFF2D9966)
                : Colors.white,
          ),
        ),
      ),
    );
  });
}


