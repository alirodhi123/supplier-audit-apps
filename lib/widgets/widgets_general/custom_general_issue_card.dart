import 'package:flutter/material.dart';

class GeneralIssueCard extends StatelessWidget {
  final int number;
  final DateTime dateTime;
  final String keterangan;
  final String photoPath;
  final String createdBy;
  final int isSynced;
  final int? idGeneralLaraLine;

  final VoidCallback? onEdit;
  final VoidCallback? onDelete;
  final VoidCallback? onTapCard;

  const GeneralIssueCard({
    super.key,
    required this.number,
    required this.dateTime,
    required this.keterangan,
    required this.photoPath,
    required this.createdBy,
    required this.isSynced,
    this.idGeneralLaraLine,
    this.onEdit,
    this.onDelete,
    this.onTapCard,
  });

  String get dateLabel =>
      "${dateTime.day}/${dateTime.month}/${dateTime.year}";

  String get timeLabel =>
      "${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}";

  bool get hasPhoto => photoPath.isNotEmpty;

  Widget photoBadge() {
    return Container(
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
    );
  }

  Widget syncedBadge() {
    if (isSynced != 1) return const SizedBox.shrink();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.blue.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: const [
          Icon(Icons.check_circle_outline, size: 14, color: Colors.blue),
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

  Widget createdByRow() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.account_circle_outlined, size: 16, color: Colors.grey),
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

        const SizedBox(width: 14),
        vpnBadge(), // ← panggil di sini
      ],
    );
  }

  Widget vpnBadge() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.vpn_key_outlined, size: 16, color: Colors.grey),
        const SizedBox(width: 4),
        Text(
          idGeneralLaraLine == 0 ? "-" : idGeneralLaraLine.toString(),
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            fontFamily: 'Poppins',
            color: Colors.grey,
          ),
        ),
      ],
    );
  }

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
                  // LEFT PANEL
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

                  // RIGHT CONTENT
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 60),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Keterangan",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey,
                              fontFamily: 'Poppins',
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            keterangan,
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

              // BOTTOM LEFT — created by
              Positioned(
                left: 110,
                bottom: 12,
                child: createdByRow(),
              ),

              // TOP RIGHT — badges
              Positioned(
                top: 10,
                right: 14,
                child: Row(
                  children: [
                    photoBadge(),
                    const SizedBox(width: 6),
                    syncedBadge(),
                  ],
                ),
              ),

              // BOTTOM RIGHT — action buttons
              Positioned(
                right: 10,
                bottom: 12,
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: onEdit,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.2),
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
                    GestureDetector(
                      onTap: onDelete,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: Colors.red.withOpacity(0.2),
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