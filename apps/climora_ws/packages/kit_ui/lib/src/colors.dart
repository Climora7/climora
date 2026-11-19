import 'package:flutter/material.dart';

/// الألوان الخمسة ثابتة من لوحة الهوية. ما عداها مقترح (القسم 6).
abstract final class ClimoraColors {
  static const deepNavy = Color(0xFF153B49);
  static const medicalTeal = Color(0xFF269D91);
  static const softMint = Color(0xFFE8F5F2);
  static const cloudWhite = Color(0xFFF5F7F9);
  static const slateText = Color(0xFF253746);

  /// مقترح: للنص الصغير والأزرار بنص أبيض (Medical Teal على الأبيض تباينه ~3.3:1 فقط).
  static const darkTeal = Color(0xFF1F7E75);

  static const danger = Color(0xFFC73E3E);
  static const warning = Color(0xFFE0A030);
  static const success = Color(0xFF2E9E6B);

  // ألوان حالة الموعد. لا تعتمد على اللون وحده: استخدم StatusPill بنص وأيقونة.
  static const statusBooked = Color(0xFF5B7083);
  static const statusConfirmed = darkTeal;
  static const statusCheckedIn = warning;
  static const statusInConsultation = deepNavy;
  static const statusCompleted = success;
  static const statusCancelled = Color(0xFF9AA5B1);
  static const statusNoShow = danger;
}
