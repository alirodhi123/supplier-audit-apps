class GeneralIssueItem {
  final int? id;
  final int? supplierAuditId;
  final String keterangan;
  final String photoPath;
  final int? idOdoo;
  final int? idLara;
  final DateTime? createdAt;
  final int isSynced;
  final String createdBy;
  final int? idGeneralLaraLine;

  GeneralIssueItem({
    this.id,
    this.supplierAuditId,
    required this.keterangan,
    required this.photoPath,
    this.idOdoo,
    this.idLara,
    this.createdAt,
    required this.isSynced,
    required this.createdBy,
    this.idGeneralLaraLine,
  });

  factory GeneralIssueItem.fromMap(Map<String, dynamic> map) {
    return GeneralIssueItem(
      id: map['id'],
      supplierAuditId: map['supplier_audit_id'],
      keterangan: map['keterangan'] ?? '',
      photoPath: map['photo_path'] ?? '',
      idOdoo: map['id_odoo'],
      idLara: map['id_lara'],
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
      isSynced: map['is_synced'] ?? 0,
      createdBy: map['created_by'] ?? '',
      idGeneralLaraLine: map['id_general_lara_line'],
    );
  }
  

  Map<String, dynamic> toMap() {
    return {
      
      'supplier_audit_id': supplierAuditId,
      'keterangan': keterangan,
      'photo_path': photoPath,
      'id_odoo': idOdoo,
      'id_lara': idLara,
      'is_synced': isSynced,
      'created_by': createdBy,
      'created_at': createdAt?.toIso8601String(),
      'id_general_lara_line': idGeneralLaraLine,
    };
  }

  GeneralIssueItem copyWith({
  int? id,
  int? supplierAuditId,
  String? keterangan,
  String? photoPath,
  int? idOdoo,
  int? idLara,
  DateTime? createdAt,
  int? isSynced,
  String? createdBy,
  int? idGeneralLaraLine,
}) {
  return GeneralIssueItem(
    id: id ?? this.id,
    supplierAuditId: supplierAuditId ?? this.supplierAuditId,
    keterangan: keterangan ?? this.keterangan,
    photoPath: photoPath ?? this.photoPath,
    idOdoo: idOdoo ?? this.idOdoo,
    idLara: idLara ?? this.idLara,
    createdAt: createdAt ?? this.createdAt,
    isSynced: isSynced ?? this.isSynced,
    createdBy: createdBy ?? this.createdBy,
    idGeneralLaraLine: idGeneralLaraLine ?? this.idGeneralLaraLine,
  );
}
}