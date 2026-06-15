import 'package:flutter/material.dart';

class AuditItem {
  final String name;
  final String status;
  final String vendorNo;
  final String vendorName;
  final String tglAudit;
  final String penanggungJawab;
  final String alamat;
  final String email;
  final String produkJasa;
  final int? totalKaryawan;
  final int? perempuan;
  final int? laki;
  final String jabatan;
  final int? id;
  final int? idOdoo;
  final int? totalIssues;
  final String auditor;
  final String telepon;
  // final List<String> auditors;

  AuditItem({
    required this.name,
    required this.status,
    required this.vendorNo,
    required this.vendorName,
    required this.tglAudit,
    required this.penanggungJawab,
    required this.alamat,
    required this.email,
    required this.produkJasa,
    required this.totalKaryawan,
    required this.perempuan,
    required this.laki,
    required this.jabatan,
    this.id,
    this.idOdoo,
    this.totalIssues,
    required this.auditor,
    required this.telepon,
    // this.auditors = const [],
  });

  factory AuditItem.fromMap(Map<String, dynamic> map) {
    return AuditItem(
      id: map['id'],
      idOdoo: map['id_odoo'],
      name: map['name'] ?? '',
      vendorName: map['vendor_name'] ?? '',
      vendorNo: map['vendor_no'] ?? '',
      status: map['state'] ?? '',
      tglAudit: map['tgl_audit'] ?? '',
      penanggungJawab: map['penanggung_jawab_data'] ?? '',
      alamat: map['alamat'] ?? '',
      email: map['email'] ?? '',
      produkJasa: map['produk_jasa'] ?? '',
      totalKaryawan: map['total_karyawan'],
      perempuan: map['perempuan'],
      laki: map['laki'],
      jabatan: map['jabatan'] ?? '',
      auditor: map['auditors'] ?? '',
      telepon: map['telepon'] ?? '',
      totalIssues: map['total_issues'] ?? 0,

    );
  }
}

class MenuItem {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  MenuItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });
}

