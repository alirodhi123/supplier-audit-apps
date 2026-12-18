import 'dart:ui';

import 'package:flutter/material.dart';

class AuditStateHelper {
  static String label(String? state) {
    switch (state) {
      case 'audit_day':
        return 'Audit Day';
      case 'audit_result':
        return 'Audit Result';
      case 'finish':
        return 'Finish';
      default:
        return state?.replaceAll('_', ' ').toUpperCase() ?? '-';
    }
  }

  // Tambahan method color
  static Color color(String? state) {
    switch (state) {
      case 'audit_day':
        return Colors.blue;
      case 'audit_result':
        return Colors.orange;
      case 'finish':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

}