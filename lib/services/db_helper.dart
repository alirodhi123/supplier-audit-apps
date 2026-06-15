import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:supplier_audit_apps/models/dashboard_audit_model.dart';

class DBHelper {
  // Singleton
  DBHelper._privateConstructor();
  static final DBHelper instance = DBHelper._privateConstructor();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'my_database.db');

    return await openDatabase( 
      path,
      version: 3, // ✔️ UPGRADE VERSION
      onCreate: _onCreate,
      // onUpgrade: _onUpgrade,
    );
  }

  // ============================================================
  // CREATE TABLES
  // ============================================================
  Future<void> _onCreate(Database db, int version) async {

    // TABEL SUPPLIER AUDIT
    await db.execute('''
      CREATE TABLE supplier_audit(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        id_odoo INTEGER,
        id_lara INTEGER,
        name TEXT,
        tgl_audit TEXT,
        seq_num INTEGER,
        vendor_no TEXT,
        vendor_name TEXT,
        state TEXT,
        penanggung_jawab_data TEXT,
        alamat TEXT,
        telepon TEXT,
        email TEXT,
        contact_person TEXT,
        produk_jasa TEXT,
        total_karyawan INTEGER,
        perempuan INTEGER,
        laki INTEGER,
        is_sync INTEGER DEFAULT 0,
        is_active INTEGER DEFAULT 0
      )
    ''');

    // TABEL AUDITOR LIST
    await db.execute('''
      CREATE TABLE auditors(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplier_audit_id INTEGER,
        employee_name TEXT,
        FOREIGN KEY(supplier_audit_id) REFERENCES supplier_audit(id) ON DELETE CASCADE
      )
    ''');

    // TABEL QUESTIONNAIRE LIST
    await db.execute('''
      CREATE TABLE quest_line(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplier_audit_id INTEGER,
        category_klausul_name TEXT,
        sub_klausul_indo TEXT,
        sub_klausul_eng TEXT,
        no_klausul INTEGER,
        answer TEXT,
        ket_evidence TEXT,
        photo_path TEXT,
        photo_paths TEXT,
        id_odoo INTEGER,
        id_lara INTEGER,
        id_quest_line INTEGER,
        id_quest_lara_line INTEGER,
        is_category INTEGER,
        is_synced INTEGER DEFAULT 0,
        is_active INTEGER DEFAULT 0,
        is_image_evidence INTEGER DEFAULT 0,
        FOREIGN KEY(supplier_audit_id) REFERENCES supplier_audit(id) ON DELETE CASCADE
      )
    ''');

    // TABEL IMPROVEMENT ISSUES
    await db.execute('''
      CREATE TABLE improvement_issue(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplier_audit_id INTEGER,
        category TEXT,
        issues TEXT,
        photo_path TEXT,
        id_odoo INTEGER,
        id_lara INTEGER,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        is_synced INTEGER DEFAULT 0,
        created_by TEXT,
        id_issues_line INTEGER,
        id_issues_lara_line INTEGER,
        FOREIGN KEY(supplier_audit_id) REFERENCES supplier_audit(id) ON DELETE CASCADE
      )
    ''');

    // TABEL GENERAL ISSUES
    await db.execute('''
      CREATE TABLE general_issue(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        supplier_audit_id INTEGER,
        keterangan TEXT,
        photo_path TEXT,
        id_odoo INTEGER,
        id_lara INTEGER,
        created_at TEXT DEFAULT CURRENT_TIMESTAMP,
        is_synced INTEGER DEFAULT 0,
        created_by TEXT,
        id_general_lara_line INTEGER,
        FOREIGN KEY(supplier_audit_id) REFERENCES supplier_audit(id) ON DELETE CASCADE
      )
    ''');

  }

  // ============================================================
  // CUSTOM QUERIES
  // ============================================================

  // ========= QUERY DASHBOARD AUDIT =========
  Future<List<Map<String, dynamic>>> getDashboardAudit() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT 
        s.id,
        COALESCE(s.name, '') AS name,
        COALESCE(s.tgl_audit, '') AS tgl_audit,
        COALESCE(s.id_odoo, 0) AS id_odoo,
        COALESCE(s.id_lara, 0) AS id_lara,
        COALESCE(s.vendor_no, '') AS vendor_no,
        COALESCE(s.vendor_name, '') AS vendor_name,
        COALESCE(s.state, '') AS state,
        COALESCE(s.penanggung_jawab_data, '') AS penanggung_jawab_data,
        COALESCE(s.is_sync, 0) AS is_sync,
        COALESCE(s.alamat, '') AS alamat,
        COALESCE(s.telepon, '') AS telepon,
        COALESCE(s.email, '') AS email,
        COALESCE(s.contact_person, '') AS contact_person,
        COALESCE(s.produk_jasa, '') AS produk_jasa,
        COALESCE(s.total_karyawan, 0) AS total_karyawan,
        COALESCE(s.perempuan, 0) AS perempuan,
        COALESCE(s.laki, 0) AS laki,

        COALESCE((
          SELECT GROUP_CONCAT(employee_name, ' • ')
          FROM auditors a2
          WHERE a2.supplier_audit_id = s.id
        ), '-') AS auditors,

        COALESCE(COUNT(DISTINCT i.id), 0) AS total_issues


      FROM supplier_audit s

      LEFT JOIN auditors a 
        ON a.supplier_audit_id = s.id

      LEFT JOIN improvement_issue i
        ON i.supplier_audit_id = s.id

      GROUP BY s.id
      ORDER BY s.tgl_audit DESC;
    ''');


    return result;
  }

  // ===========================
  // QUERY UNTUK UPDATE ISSUE BASED ON supplier_audit_id YG AKTIF
  // ===========================
  Future<List<Map<String, dynamic>>> getIssuesAudit(int supplierAuditId) async {
    final db = await instance.database;
    print("UPDATE ISSUE WHERE ANDROID ID = $supplierAuditId");

    final result = await db.rawQuery('''
      SELECT 
        s.id,
        COALESCE(s.supplier_audit_id, 0) AS supplier_audit_id,
        COALESCE(s.category, '') AS category,
        COALESCE(s.issues, '') AS issues,
        COALESCE(s.photo_path, '') AS photo_path,
        COALESCE(s.id_odoo, 0) AS id_odoo,
        COALESCE(s.id_lara, 0) AS id_lara,
        s.created_at,
        COALESCE(s.is_synced, 0) AS is_synced,
        COALESCE(s.created_by, '') AS created_by,
        COALESCE(s.id_issues_line, 0) AS id_issues_line,
        COALESCE(s.id_issues_lara_line, 0) AS id_issues_lara_line
      FROM improvement_issue s
      WHERE s.supplier_audit_id = ?
      ORDER BY s.id ASC;
    ''', [supplierAuditId]);

    return result;
  }

  // ===========================
  // QUERY UNTUK UPDATE QUEST BASED ON supplier_audit_id YG AKTIF
  // ===========================
  Future<List<Map<String, dynamic>>> getQuestAudit(int supplierAuditId) async {
    final db = await instance.database;
    print("UPDATE QUEST WHERE ANDROID ID = $supplierAuditId");

    final result = await db.rawQuery('''
      SELECT 
        s.id,
        COALESCE(s.supplier_audit_id, 0) AS supplier_audit_id,
        COALESCE(s.category_klausul_name, '') AS category_klausul_name,
        COALESCE(s.sub_klausul_indo, '') AS sub_klausul_indo,
        COALESCE(s.sub_klausul_eng, '') AS sub_klausul_eng,
        COALESCE(s.photo_path, '') AS photo_path,
        COALESCE(s.photo_paths, '') AS photo_paths,
        COALESCE(s.answer, '') AS answer,
        COALESCE(s.ket_evidence, '') AS ket_evidence,
        COALESCE(s.id_odoo, 0) AS id_odoo,
        COALESCE(s.id_lara, 0) AS id_lara,
        COALESCE(s.no_klausul, 0) AS no_klausul,
        COALESCE(s.is_synced, 0) AS is_synced,
        COALESCE(s.is_image_evidence, 0) AS is_image_evidence,
        COALESCE(s.is_category, 0) AS is_category,
        COALESCE(s.id_quest_line, 0) AS id_quest_line,
        COALESCE(s.id_quest_lara_line, 0) AS id_quest_lara_line
      FROM quest_line s
      WHERE s.supplier_audit_id = ?
      ORDER BY s.id ASC;
    ''', [supplierAuditId]);

    return result;
  }


  // ===========================
  // QUERY UNTUK GET GENERAL ISSUE BASED ON supplier_audit_id
  // ===========================
  Future<List<Map<String, dynamic>>> getGeneralIssuesAudit(int supplierAuditId) async {
    final db = await instance.database;
    print("GET GENERAL ISSUE WHERE ANDROID ID = $supplierAuditId");

    final result = await db.rawQuery('''
      SELECT 
        s.id,
        COALESCE(s.supplier_audit_id, 0) AS supplier_audit_id,
        COALESCE(s.keterangan, '') AS keterangan,
        COALESCE(s.photo_path, '') AS photo_path,
        COALESCE(s.id_odoo, 0) AS id_odoo,
        COALESCE(s.id_lara, 0) AS id_lara,
        s.created_at,
        COALESCE(s.is_synced, 0) AS is_synced,
        COALESCE(s.created_by, '') AS created_by,
        COALESCE(s.id_general_lara_line, 0) AS id_general_lara_line
      FROM general_issue s
      WHERE s.supplier_audit_id = ?
      ORDER BY s.id ASC;
    ''', [supplierAuditId]);

    return result;
  }


  Future<Map<String, dynamic>?> getAuditById(int id) async {
    final db = await instance.database;
    final result = await db.query('supplier_audit', where: 'id = ?', whereArgs: [id], limit: 1);
    return result.isNotEmpty ? result.first : null;
  }

  // SEARCH BY VENDOR NAME IN DASHBOARD
  Future<List<AuditItem>> searchSupplierAudit(String keyword) async {
    final db = await database;

    final result = await db.query(
      'supplier_audit',
      where: '''
        vendor_name LIKE ? 
        OR vendor_no LIKE ?
      ''',
      whereArgs: ['%$keyword%', '%$keyword%'],
      orderBy: 'tgl_audit DESC',
    );

    return result.map((e) => AuditItem.fromMap(e)).toList();
  }

  // ============================================================
  // IN GENERAL ISSUE
  // ============================================================
  // FETCH BY SUPPLIER AUDIT ID
  Future<List<Map<String, dynamic>>> getGeneralIssues(int supplierAuditId) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT 
        s.id,
        COALESCE(s.supplier_audit_id, 0) AS supplier_audit_id,
        COALESCE(s.keterangan, '') AS keterangan,
        COALESCE(s.photo_path, '') AS photo_path,
        COALESCE(s.id_odoo, 0) AS id_odoo,
        COALESCE(s.id_lara, 0) AS id_lara,
        s.created_at,
        COALESCE(s.is_synced, 0) AS is_synced,
        COALESCE(s.created_by, '') AS created_by,
        COALESCE(s.id_general_lara_line, 0) AS id_general_lara_line
      FROM general_issue s
      WHERE s.supplier_audit_id = ?
      ORDER BY s.id ASC;
    ''', [supplierAuditId]);

    return result;
  }

  // INSERT
  Future<int> insertGeneralIssue(Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.insert('general_issue', data);
  }

  // UPDATE
  Future<int> updateGeneralIssue(int id, Map<String, dynamic> data) async {
    final db = await instance.database;
    return await db.update(
      'general_issue',
      data,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // DELETE
  Future<int> deleteGeneralIssue(int id) async {
    final db = await instance.database;
    return await db.delete(
      'general_issue',
      where: 'id = ?',
      whereArgs: [id],
    );
  }


  // ============================================================
  // CLEANUP OLD DATA
  // ============================================================
  Future<void> deleteOldData() async {
    final db = await database;

    final now = DateTime.now();
    final currentMonth =
        "${now.year}-${now.month.toString().padLeft(2, '0')}";

    // await db.delete(
    //   'supplier_audit',
    //   where: "strftime('%Y-%m', tgl_audit) != ?",
    //   whereArgs: [currentMonth],
    // );

    final deletedCount = await db.delete(
      'supplier_audit',
      where: "state != ?",
      whereArgs: ['audit_day'],
    );

    if (deletedCount > 0) {
      print(' [DELETE] berhasil delete $deletedCount data');
    } else {
      print('tidak ada data untuk di delete');
    }

  }

}
