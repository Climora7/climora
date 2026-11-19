import '../../l10n/strings.dart';

/// Converts Arabic-Indic / Persian digits to Latin digits.
String normalizeDigits(String input) {
  const arabic = '٠١٢٣٤٥٦٧٨٩';
  const persian = '۰۱۲۳۴۵۶۷۸۹';
  final b = StringBuffer();
  for (final r in input.runes) {
    final ch = String.fromCharCode(r);
    final a = arabic.indexOf(ch);
    final p = persian.indexOf(ch);
    b.write(a >= 0 ? '$a' : (p >= 0 ? '$p' : ch));
  }
  return b.toString();
}

/// Returns "+20XXXXXXXXXX" for a valid Egyptian mobile number, or null.
String? normalizeEgyptPhone(String raw) {
  var s = normalizeDigits(raw).replaceAll(RegExp(r'[\s\-()]'), '');
  if (s.startsWith('+20')) {
    s = s.substring(3);
  } else if (s.startsWith('0020')) {
    s = s.substring(4);
  } else if (s.startsWith('0')) {
    s = s.substring(1);
  }
  return RegExp(r'^1[0125]\d{8}$').hasMatch(s) ? '+20$s' : null;
}

abstract final class Validators {
  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');

  static String? email(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return S.errEmailRequired;
    return _email.hasMatch(s) ? null : S.errEmailInvalid;
  }

  static String? password(String? v) {
    final s = v ?? '';
    if (s.isEmpty) return S.errPasswordRequired;
    return s.length >= 8 ? null : S.errPasswordShort;
  }

  static String? loginPassword(String? v) =>
      (v ?? '').isEmpty ? S.errPasswordRequired : null;

  static String? fullName(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return S.errNameRequired;
    final words = s.split(RegExp(r'\s+'));
    final ok = words.length >= 4 &&
        words.every((w) => w.length >= 2 && RegExp(r'^[\p{L}\u064B-\u065F\-\x27]+$', unicode: true).hasMatch(w));
    return ok ? null : S.errNameFull;
  }

  /// Optional-by-checkbox WhatsApp number (same rules as the phone).
  static String? whatsapp(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return S.errPhoneRequired;
    return normalizeEgyptPhone(s) == null ? S.errWhatsappInvalid : null;
  }

  static String? phone(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return S.errPhoneRequired;
    return normalizeEgyptPhone(s) == null ? S.errPhoneInvalid : null;
  }

  static String? Function(String?) confirm(String Function() original) =>
      (v) => v == original() ? null : S.errPasswordMismatch;
}

/// 0..4 score used by the strength meter.
int passwordStrength(String p) {
  if (p.isEmpty) return 0;
  var score = 0;
  if (p.length >= 8) score++;
  if (RegExp(r'[a-z]').hasMatch(p) && RegExp(r'[A-Z]').hasMatch(p)) score++;
  if (RegExp(r'\d').hasMatch(p)) score++;
  if (RegExp(r'[^A-Za-z0-9]').hasMatch(p) || p.length >= 12) score++;
  return score;
}
