import 'dart:ffi';

class ImprovementModel {
  final int? id;
  final int supplierAuditId;
  final String issues;
  final String category;
  final String photoPath;
  final int? idOdoo;
  final int? idLara;
  final String? createdAt;
  final int isSynced;
  final String createdBy;
  final int? idIssuesLine;
  final int? idIssuesLaraLine;

  ImprovementModel({
    this.id,
    required this.supplierAuditId,
    required this.issues,
    required this.category,
    required this.photoPath,
    this.idOdoo,
    this.idLara,
    this.idIssuesLine,
    this.idIssuesLaraLine,
    this.createdAt,
    this.isSynced = 0,
    required this.createdBy,
  });

  Map<String, dynamic> toMap() {
    return {
      "id": id,
      "supplier_audit_id": supplierAuditId,
      "category": category,
      "issues": issues,
      "photo_path": photoPath,
      "id_odoo": idOdoo,
      "id_lara": idLara,
      "created_at": createdAt,
      "is_synced": isSynced,
      "created_by": createdBy,
      "id_issues_line": idIssuesLine,
      "id_issues_lara_line": idIssuesLaraLine,
    };
  }

  // OPTIONAL kalau nanti dari JSON API
  // factory ImprovementModel.fromJson(Map<String, dynamic> json) {
  //   return ImprovementModel(
  //     id: json['id'],
  //     issues: json['issues'],
  //     category: json['category'],
  //     photoPath: json['photoPath'],
  //   );
  // }

  factory ImprovementModel.fromMap(Map<String, dynamic> map) {
    return ImprovementModel(
      id: map["id"] as int?,
      supplierAuditId: (map["supplier_audit_id"] as int?) ?? 0,
      category: map["category"]?.toString() ?? "-",
      issues: map["issues"]?.toString() ?? "-",
      photoPath: map["photo_path"]?.toString() ?? "",
      idOdoo: map["id_odoo"] as int?,
      idLara: map["id_lara"] as int?,
      idIssuesLine: map["id_issues_line"] as int?,
      idIssuesLaraLine: map["id_issues_lara_line"] as int?,
      createdAt: map["created_at"]?.toString(),
      isSynced: (map["is_synced"] as int?) ?? 0,
      createdBy: map["created_by"]?.toString() ?? "-",
    );
  }


  ImprovementModel copyWith({
    int? id,
    int? supplierAuditId,
    String? issues,
    String? category,
    String? photoPath,
    int? idOdoo,
    int? idLara,
    int? idIssuesLine,
    int? idIssuesLaraLine,
    String? createdAt,
    int? isSynced,
    String? createdBy,
  }) {
    return ImprovementModel(
      id: id ?? this.id,
      supplierAuditId: supplierAuditId ?? this.supplierAuditId,
      issues: issues ?? this.issues,
      category: category ?? this.category,
      photoPath: photoPath ?? this.photoPath,
      idOdoo: idOdoo ?? this.idOdoo,
      idLara: idLara ?? this.idLara,
      idIssuesLine: idIssuesLine ?? this.idIssuesLine,
      idIssuesLaraLine: idIssuesLaraLine ?? this.idIssuesLaraLine,
      createdAt: createdAt ?? this.createdAt,
      isSynced: isSynced ?? this.isSynced,
      createdBy: createdBy ?? this.createdBy,
    );
  }
}