import 'dart:convert';

class Questionnaire {
  final int id;
  final int supplierAuditId;
  final String categoryName;
  final String questionIndo;
  final String questionEng;
  final int noKlausul;
  final String? answer;
  final String? ketEvidence;
  final String? photoPath;
  List<String>? photoPaths;
  final int? idQuestLine;
  final int? idQuestLaraLine;
  final int? idOdoo;
  final int? idLara;
  final bool isCategory;
  final bool isSynced;

  Questionnaire({
    required this.id,
    required this.supplierAuditId,
    required this.categoryName,
    required this.questionIndo,
    required this.questionEng,
    required this.noKlausul,
    this.answer,
    this.ketEvidence,
    this.photoPath,
    this.photoPaths,
    this.idQuestLine,
    this.idQuestLaraLine,
    this.idOdoo,
    this.idLara,
    required this.isCategory,
    required this.isSynced,
  });

  @override
  String toString() {
    return 'Questionnaire(id: $id, supplierAuditId: $supplierAuditId, questionIndo: $questionIndo, questionEng: $questionEng, answer: $answer, photoPath: $photoPath, photoPaths: $photoPaths, idQuestLine: $idQuestLine, idOdoo: $idOdoo, idQuestlaraLine: $idQuestLaraLine, idLara: $idLara, isCategory: $isCategory, isSynced: $isSynced, noKlausul: $noKlausul, categoryName: $categoryName, ketEvidence: $ketEvidence)';
  }


  factory Questionnaire.fromMap(Map<String, dynamic> map) {
    print("🔥 FROM MAP KET MODEL: ${map['ket_evidence']}");
    print("🔥 FROM MAP SOURCE: $map");
    return Questionnaire(
      id: map['id'] ?? 0,
      supplierAuditId: map['supplier_audit_id'] ?? 0,
      categoryName: map['category_klausul_name'] ?? '',
      questionIndo: map['sub_klausul_indo'] ?? '',
      questionEng: map['sub_klausul_eng'] ?? '',
      noKlausul: map['no_klausul'] ?? 0,
      answer: map['answer'],
      photoPath: map['photo_path'],

      // ✅ TAMBAHAN (AMAN)
      photoPaths: map['photo_paths'] != null && map['photo_paths'] != ''
      ? List<String>.from(jsonDecode(map['photo_paths']))
      : [],

      idQuestLine: map['id_quest_line'],
      idQuestLaraLine: map['id_quest_lara_line'],
      idOdoo: map['id_odoo'],
      idLara: map['id_lara'],
      isCategory: map['is_category'] == 1,
      isSynced: map['is_synced'] == 1,
      ketEvidence: map['ket_evidence']?.toString() ?? "",
    );
  }

  Questionnaire copyWith({
    int? id,
    int? supplierAuditId,
    String? categoryName,
    String? questionIndo,
    String? questionEng,
    int? noKlausul,
    String? answer,
    String? ketEvidence,
    String? photoPath,
    List<String>? photoPaths,
    int? idQuestLine,
    int? idQuestLaraLine,
    int? idOdoo,
    int? idLara,
    bool? isCategory, 
    bool? isSynced, 
    required int isImageEvidence,
  }) {
    return Questionnaire(
      id: id ?? this.id,
      supplierAuditId: supplierAuditId ?? this.supplierAuditId,
      categoryName: categoryName ?? this.categoryName,
      questionIndo: questionIndo ?? this.questionIndo,
      questionEng: questionEng ?? this.questionEng,
      noKlausul: noKlausul ?? this.noKlausul,
      answer: answer ?? this.answer,
      ketEvidence: ketEvidence ?? this.ketEvidence,
      photoPath: photoPath ?? this.photoPath,
      photoPaths: photoPaths ?? this.photoPaths,
      idQuestLine: idQuestLine ?? this.idQuestLine,
      idQuestLaraLine: idQuestLaraLine ?? this.idQuestLaraLine,
      idOdoo: idOdoo ?? this.idOdoo,
      idLara: idLara ?? this.idLara,
      isCategory: isCategory ?? this.isCategory,
      isSynced: isSynced ?? this.isSynced,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'supplier_audit_id': supplierAuditId,
      'category_klausul_name': categoryName,
      'sub_klausul_indo': questionIndo,
      'sub_klausul_eng': questionEng,
      'no_klausul': noKlausul,
      'answer': answer,
      'ket_evidence': ketEvidence,
      'photo_path': photoPath,
      'photo_paths': photoPaths != null ? jsonEncode(photoPaths) : null,
      'id_quest_line': idQuestLine,
      'id_quest_lara_line': idQuestLaraLine,
      'id_odoo': idOdoo,
      'id_lara': idLara,
      'is_category': isCategory ? 1 : 0,
      'is_synced': isSynced ? 1 : 0,
    };
  }
}
