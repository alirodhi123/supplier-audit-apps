import 'dart:ui';

import 'package:flutter/material.dart';

class AuditStateHelper {
  static String label(String? state) {
    switch (state) {
      case 'audit_day':
        return 'Audit Day';
      case 'approved':
        return 'Approved';
      case 'pending':
        return 'Pending';
      case 'rejected':
        return 'Rejected';
      default:
        return state?.replaceAll('_', ' ').toUpperCase() ?? '-';
    }
  }

  // Tambahan method color
  static Color color(String? state) {
    switch (state) {
      case 'audit_day':
        return Colors.blue;
      case 'approved':
        return Colors.green;
      case 'pending':
        return Colors.orange;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

}