import 'package:flutter/material.dart';

class ImprovementIssueCard extends StatelessWidget {
  final int number;
  final DateTime dateTime;
  final String issues;
  final String category;
  final String photoPath;
  final String createdBy;
  final int isSynced;
  final int idIssuesLine;
  final int idIssuesLaraLine;
 

  final VoidCallback? onView;
  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTapCard;

  const ImprovementIssueCard({
    super.key,
    required this.number,
    required this.dateTime,
    required this.issues,
    required this.category,
    required this.photoPath,
    required this.createdBy,
    required this.isSynced,
    required this.idIssuesLine,
    required this.idIssuesLaraLine,
    this.onView,
    this.onEdit,
    this.onDelete,
    this.onTapCard,
  });

  String get dateLabel =>
      "${dateTime.day}/${dateTime.month}/${dateTime.year}";

  String get timeLabel =>
      "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";

  bool get hasPhoto => photoPath.isNotEmpty;

  /// ===============================
  /// CATEGORY BADGE
  /// ===============================
  Widget categoryBadge() {
    final isMayor = category.toLowerCase() == "mayor";
    final isCritically = category.toLowerCase() == "critically";

    final bgColor = isCritically
    ? Colors.purple.withOpacity(0.12)
    : isMayor
        ? Colors.red.withOpacity(0.12)
        : Colors.orange.withOpacity(0.12);

    final textColor = isCritically
        ? Colors.purple
        : isMayor
            ? Colors.red
            : Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        category.toUpperCase(),
        style: TextStyle(
          fontFamily: "Poppins",
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }

  /// ===============================
  /// CATEGORY + BY + Odoo Issue Line
  /// ===============================
  Widget categoryWithBy() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        categoryBadge(),
        const SizedBox(width: 10),

        /// USER ICON + BY
        Row(
          children: [
            const Icon(
              Icons.account_circle_outlined,
              size: 16,
              color: Colors.grey,
            ),
            const SizedBox(width: 4),
            Text(
              createdBy,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                fontFamily: 'Poppins',
                color: Colors.grey,
              ),
            ),
          ],
        ),

        const SizedBox(width: 14),

        /// KEY ICON + ODOO LINE
        Row(
          children: [
            Icon(
              Icons.vpn_key_outlined,
              size: 16,
              color: Colors.grey,
            ),
            SizedBox(width: 4),
            Text(
              idIssuesLaraLine == 0 ? "-" : idIssuesLaraLine.toString(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                fontFamily: 'Poppins',
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ],
    );
  }



  /// ===============================
  /// ACTION BUTTON
  /// ===============================
  Widget actionButton({
    required IconData icon,
    required Color color,
    required VoidCallback? onTap,
  }) {
    return Material(
      color: color.withOpacity(0.12),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 18, color: color),
        ),
      ),
    );
  }

  /// ===============================
  /// PHOTO BADGE
  /// ===============================
  Widget photoBadge() {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: hasPhoto
                ? const Color(0xFF37BC7D).withOpacity(0.12)
                : Colors.grey.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                hasPhoto ? Icons.camera_alt_rounded : Icons.block,
                size: 14,
                color: hasPhoto ? const Color(0xFF37BC7D) : Colors.grey,
              ),
              const SizedBox(width: 4),
              Text(
                hasPhoto ? "Photo" : "No Photo",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  fontFamily: 'Poppins',
                  color: hasPhoto ? const Color(0xFF37BC7D) : Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

    /// ===============================
    /// SYNCED BADGE
    /// ===============================
    Widget syncedBadge({required int isSynced}) {
      if (isSynced != 1) return const SizedBox.shrink(); // tidak tampil kalau 0

      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.blue.withOpacity(0.12), // tipis seperti photo badge
          borderRadius: BorderRadius.circular(20), // oval
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: const [
            Icon(
              Icons.check_circle_outline,
              size: 14,
              color: Colors.blue,
            ),
            SizedBox(width: 4),
            Text(
              "Synced",
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                fontFamily: 'Poppins',
                color: Colors.blue,
              ),
            ),
          ],
        ),
      );
    }




  /// ===============================
  /// MAIN BUILD
  /// ===============================
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTapCard,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 12,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Stack(
            children: [
              Row(
                children: [
                  /// LEFT PANEL
                  Container(
                    width: 95,
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    decoration: const BoxDecoration(
                      color: Color(0xFF37BC7D),
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(20),
                        bottomLeft: Radius.circular(20),
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          number.toString(),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          dateLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          timeLabel,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ],
                    ),
                  ),

                  /// RIGHT CONTENT
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 60),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          /// ISSUES LABEL
                          const Text(
                            "Issues",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          const SizedBox(height: 6),

                          /// ISSUES TEXT
                          Text(
                            issues,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              fontFamily: 'Poppins',
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              /// CATEGORY + BY LABEL (BOTTOM LEFT)
              Positioned(
                left: 110,
                bottom: 12,
                child: categoryWithBy(), // ✅ Badge + By: username
              ),

              // TOP RIGHT BADGES
              Positioned(
                top: 10,
                right: 14,
                child: Row(
                  children: [
                    // Hanya photoBadge
                    photoBadge(),

                    const SizedBox(width: 6),

                    // Badge Sync, muncul hanya jika isSynced == 1
                    syncedBadge(isSynced: isSynced)
                  ],
                ),
              ),



              /// ACTION BUTTONS
              Positioned(
                right: 10,
                bottom: 12,
                child: Row(
                  children: [
                    // Edit button
                    GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.2), // background tipis orange
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.edit_outlined, color: Colors.orange, size: 16),
                            SizedBox(width: 4),
                            Text(
                              "Edit",
                              style: TextStyle(
                                color: Colors.orange,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(width: 6),

                    // Delete button
                    GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2), // background tipis merah
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: const [
                            Icon(Icons.delete_outline, color: Colors.red, size: 16),
                            SizedBox(width: 4),
                            Text(
                              "Delete",
                              style: TextStyle(
                                color: Colors.red,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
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

